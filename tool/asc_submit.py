# -*- coding: utf-8 -*-
"""App Store Connect API でバージョン更新（マーケティングURL・ビルド差し替え・審査提出）を行う。

使い方（通常は GitHub Actions `.github/workflows/asc-submit.yml` から実行）:
    python tool/asc_submit.py --version 1.1.0 --build 110 \
        --marketing-url https://hikuzawa.github.io/garagenote-support.html --submit
"""

import argparse
import json
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import asc_key  # noqa: E402

try:
    import jwt
except ImportError:
    sys.exit("PyJWT が要ります: pip install pyjwt cryptography")

PRIVATE_KEY, KEY_ID, ISSUER_ID = asc_key.load()
APP_ID = os.environ.get("APP_STORE_APPLE_ID", "6801451120")

EDITABLE_STATES = {
    "PREPARE_FOR_SUBMISSION",
    "DEVELOPER_REJECTED",
    "REJECTED",
    "METADATA_REJECTED",
}


def make_token() -> str:
    now = int(time.time())
    return jwt.encode(
        {"iss": ISSUER_ID, "iat": now, "exp": now + 1200, "aud": "appstoreconnect-v1"},
        PRIVATE_KEY,
        algorithm="ES256",
        headers={"kid": KEY_ID, "typ": "JWT"},
    )


def api(method: str, path: str, body=None):
    headers = {"Authorization": f"Bearer {make_token()}"}
    data_bytes = None
    if body is not None:
        headers["Content-Type"] = "application/json"
        data_bytes = json.dumps(body).encode("utf-8")

    req = urllib.request.Request(
        f"https://api.appstoreconnect.apple.com{path}",
        data=data_bytes,
        headers=headers,
        method=method,
    )
    try:
        with urllib.request.urlopen(req, timeout=30) as res:
            raw = res.read().decode("utf-8", "replace")
            return res.status, (json.loads(raw) if raw.strip() else {})
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8", "replace")
        try:
            payload = json.loads(raw) if raw.strip() else {}
        except json.JSONDecodeError:
            payload = {"raw": raw[:2000]}
        return e.code, payload


def fail(msg: str, payload=None) -> None:
    print(f"ERROR: {msg}", file=sys.stderr)
    if payload is not None:
        print(json.dumps(payload, ensure_ascii=False, indent=2), file=sys.stderr)
    sys.exit(1)


def get_version(version_str: str):
    q = urllib.parse.urlencode(
        {"filter[platform]": "IOS", "filter[versionString]": version_str}
    )
    status, data = api("GET", f"/v1/apps/{APP_ID}/appStoreVersions?{q}")
    if status != 200:
        fail(f"appStoreVersions 取得失敗 (HTTP {status})", data)
    items = data.get("data") or []
    if not items:
        fail(f"iOS バージョン {version_str} が見つかりませんでした", data)
    return items[0]


def update_localizations(version_id: str, marketing_url: str) -> None:
    print(f"\n--- 2. ローカライズURL確認・更新 ({marketing_url}) ---")
    status, data = api(
        "GET", f"/v1/appStoreVersions/{version_id}/appStoreVersionLocalizations?limit=50"
    )
    if status != 200:
        fail(f"appStoreVersionLocalizations 取得失敗 (HTTP {status})", data)

    locs = data.get("data") or []
    if not locs:
        fail("appStoreVersionLocalizations が空です", data)

    for loc in locs:
        loc_id = loc["id"]
        attrs = loc.get("attributes") or {}
        locale = attrs.get("locale")
        cur_support = attrs.get("supportUrl")
        cur_marketing = attrs.get("marketingUrl")
        print(
            f"  [{locale}] current supportUrl={cur_support!r}, "
            f"marketingUrl={cur_marketing!r}"
        )

        patch_attrs = {}
        if cur_marketing != marketing_url:
            patch_attrs["marketingUrl"] = marketing_url
        if not cur_support:
            patch_attrs["supportUrl"] = marketing_url

        if not patch_attrs:
            print(f"  [{locale}] 変更なし")
            continue

        p_status, p_data = api(
            "PATCH",
            f"/v1/appStoreVersionLocalizations/{loc_id}",
            {
                "data": {
                    "type": "appStoreVersionLocalizations",
                    "id": loc_id,
                    "attributes": patch_attrs,
                }
            },
        )
        if p_status != 200:
            fail(f"[{locale}] ローカライズ更新失敗 (HTTP {p_status})", p_data)
        updated = (p_data.get("data") or {}).get("attributes") or {}
        print(
            f"  [{locale}] updated supportUrl={updated.get('supportUrl')!r}, "
            f"marketingUrl={updated.get('marketingUrl')!r}"
        )


def wait_and_attach_build(version_id: str, build_number: str) -> None:
    print(f"\n--- 3. ビルド {build_number} の状態確認・紐付け ---")
    q = urllib.parse.urlencode(
        {"filter[app]": APP_ID, "filter[version]": build_number, "limit": "5"}
    )
    build = None
    max_attempts = 8
    for attempt in range(1, max_attempts + 1):
        status, data = api("GET", f"/v1/builds?{q}")
        if status != 200:
            fail(f"builds 取得失敗 (HTTP {status})", data)
        matches = data.get("data") or []
        if matches:
            build = matches[0]
            state = (build.get("attributes") or {}).get("processingState")
            print(f"  [attempt {attempt}/{max_attempts}] build {build_number}: state={state}")
            if state == "VALID":
                break
            if state in ("FAILED", "INVALID"):
                fail(f"ビルド {build_number} の処理が失敗しました (state={state})", build)
        else:
            print(
                f"  [attempt {attempt}/{max_attempts}] build {build_number}: "
                "まだ一覧に出ていません"
            )
        if attempt < max_attempts:
            time.sleep(30)

    if not build or (build.get("attributes") or {}).get("processingState") != "VALID":
        state = (build.get("attributes") or {}).get("processingState") if build else "NOT_FOUND"
        fail(f"ビルド {build_number} が VALID になりませんでした (state={state})")

    build_id = build["id"]

    # 差し替え前のビルドを表示（未紐付けでも続行）
    cur_status, cur_data = api("GET", f"/v1/appStoreVersions/{version_id}/build")
    if cur_status == 200 and cur_data.get("data"):
        prev_ver = (cur_data["data"].get("attributes") or {}).get("version")
        print(f"  差し替え前のビルド: {prev_ver}")
    else:
        print(f"  差し替え前のビルド: なし (HTTP {cur_status})")

    p_status, p_data = api(
        "PATCH",
        f"/v1/appStoreVersions/{version_id}/relationships/build",
        {"data": {"type": "builds", "id": build_id}},
    )
    if p_status not in (200, 204):
        fail(f"ビルド紐付け失敗 (HTTP {p_status})", p_data)

    v_status, v_data = api("GET", f"/v1/appStoreVersions/{version_id}/build")
    if v_status != 200 or not v_data.get("data"):
        fail(f"紐付け後のビルド確認失敗 (HTTP {v_status})", v_data)
    attached_ver = (v_data["data"].get("attributes") or {}).get("version")
    if str(attached_ver) != str(build_number):
        fail(f"紐付け後ビルド番号が不一致: expected={build_number}, actual={attached_ver}")
    print(f"  紐付け確認OK: build {attached_ver} (id={build_id})")


def submit_for_review(version_id: str) -> str:
    print("\n--- 4. App Store Review 提出 ---")
    status, data = api(
        "GET", f"/v1/apps/{APP_ID}/reviewSubmissions?filter[platform]=IOS&limit=20"
    )
    if status != 200:
        fail(f"reviewSubmissions 取得失敗 (HTTP {status})", data)

    submissions = data.get("data") or []
    print(f"  既存の reviewSubmissions: {len(submissions)}件")
    sub_id = None
    for s in submissions:
        a = s.get("attributes") or {}
        print(
            f"    id={s['id']} state={a.get('state')} "
            f"submittedDate={a.get('submittedDate')}"
        )
        if sub_id is None and a.get("state") in ("READY_FOR_REVIEW", "UNRESOLVED_ISSUES"):
            sub_id = s["id"]

    if sub_id:
        print(f"  既存の下書き submission を再利用します: {sub_id}")
    else:
        c_status, c_data = api(
            "POST",
            "/v1/reviewSubmissions",
            {
                "data": {
                    "type": "reviewSubmissions",
                    "attributes": {"platform": "IOS"},
                    "relationships": {
                        "app": {"data": {"type": "apps", "id": APP_ID}}
                    },
                }
            },
        )
        if c_status not in (200, 201):
            fail(f"reviewSubmissions 作成失敗 (HTTP {c_status})", c_data)
        sub_id = c_data["data"]["id"]
        print(f"  新規 submission を作成しました: {sub_id}")

    i_status, i_data = api(
        "GET",
        f"/v1/reviewSubmissions/{sub_id}/items?include=appStoreVersion&limit=50",
    )
    if i_status != 200:
        fail(f"reviewSubmission items 取得失敗 (HTTP {i_status})", i_data)

    already_added = False
    for item in i_data.get("data") or []:
        item_state = (item.get("attributes") or {}).get("state")
        rel = (
            (item.get("relationships") or {}).get("appStoreVersion") or {}
        ).get("data") or {}
        if rel.get("id") == version_id and item_state != "REMOVED":
            already_added = True
            print(f"  バージョンは既に提出項目に含まれています (item={item['id']}, state={item_state})")
            break

    if not already_added:
        a_status, a_data = api(
            "POST",
            "/v1/reviewSubmissionItems",
            {
                "data": {
                    "type": "reviewSubmissionItems",
                    "relationships": {
                        "reviewSubmission": {
                            "data": {"type": "reviewSubmissions", "id": sub_id}
                        },
                        "appStoreVersion": {
                            "data": {"type": "appStoreVersions", "id": version_id}
                        },
                    },
                }
            },
        )
        if a_status not in (200, 201):
            fail(f"reviewSubmissionItems 追加失敗 (HTTP {a_status})", a_data)
        print(f"  バージョンを提出項目に追加しました (item={a_data['data']['id']})")

    s_status, s_data = api(
        "PATCH",
        f"/v1/reviewSubmissions/{sub_id}",
        {
            "data": {
                "type": "reviewSubmissions",
                "id": sub_id,
                "attributes": {"submitted": True},
            }
        },
    )
    if s_status != 200:
        fail(f"reviewSubmission 提出失敗 (HTTP {s_status})", s_data)
    sub_state = ((s_data.get("data") or {}).get("attributes") or {}).get("state")
    print(f"  提出リクエスト完了: submission={sub_id} state={sub_state}")
    return str(sub_state)


def print_summary(version_str: str, version_id: str, submission_state: str | None) -> None:
    print("\n=== SUMMARY ===")
    v = get_version(version_str)
    va = v.get("attributes") or {}
    print(f"  version          : {va.get('versionString')} (id={version_id})")
    print(f"  appVersionState  : {va.get('appVersionState')}")
    print(f"  releaseType      : {va.get('releaseType')}")
    if submission_state is not None:
        print(f"  submissionState  : {submission_state}")

    b_status, b_data = api("GET", f"/v1/appStoreVersions/{version_id}/build")
    if b_status == 200 and b_data.get("data"):
        ba = b_data["data"].get("attributes") or {}
        print(
            f"  attachedBuild    : {ba.get('version')} "
            f"(state={ba.get('processingState')})"
        )
    else:
        print(f"  attachedBuild    : 取得できず (HTTP {b_status})")

    l_status, l_data = api(
        "GET", f"/v1/appStoreVersions/{version_id}/appStoreVersionLocalizations?limit=50"
    )
    if l_status == 200:
        for loc in l_data.get("data") or []:
            la = loc.get("attributes") or {}
            print(
                f"  [{la.get('locale')}] marketingUrl={la.get('marketingUrl')!r}, "
                f"supportUrl={la.get('supportUrl')!r}"
            )


def main() -> None:
    parser = argparse.ArgumentParser(description="App Store Connect 提出スクリプト")
    parser.add_argument("--version", default="1.1.0", help="対象iOSバージョン")
    parser.add_argument("--build", required=True, help="紐付けるビルド番号")
    parser.add_argument("--marketing-url", default="", help="設定するマーケティングURL")
    parser.add_argument("--submit", action="store_true", help="審査へ提出する")
    args = parser.parse_args()

    print(f"--- 1. バージョン確認 ({args.version}) ---")
    v = get_version(args.version)
    version_id = v["id"]
    attrs = v.get("attributes") or {}
    state = attrs.get("appVersionState")
    release_type = attrs.get("releaseType")
    print(
        f"  version={attrs.get('versionString')} id={version_id} "
        f"state={state} releaseType={release_type}"
    )
    if state not in EDITABLE_STATES:
        fail(f"バージョン {args.version} は編集可能状態ではありません (state={state})", v)

    if args.marketing_url.strip():
        update_localizations(version_id, args.marketing_url.strip())

    wait_and_attach_build(version_id, str(args.build).strip())

    submission_state = None
    if args.submit:
        submission_state = submit_for_review(version_id)

    print_summary(args.version, version_id, submission_state)


if __name__ == "__main__":
    main()
