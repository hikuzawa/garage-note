"""App Store 配布用のプロビジョニングプロファイルを作成する。

Codemagic の「Fetch profiles」は既存のプロファイルを取り込むだけで、
新しく作ることはできない。アプリを新規登録した直後はプロファイルが
存在しないので、ここで API 経由で作る。

秘密鍵の中身は表示しない。

使い方:
    python tool/create_profile.py
"""

import json
import os
import sys
import time
import urllib.error
import urllib.request

try:
    import jwt
except ImportError:
    sys.exit("PyJWT が要ります: pip install pyjwt cryptography")

KEY_PATH = os.environ.get(
    "ASC_KEY_PATH",
    r"G:\マイドライブ\仕事\事業\dev\document\appledeveloper\AuthKey_RQCLN4L44P.p8",
)
KEY_ID = os.environ.get("ASC_KEY_ID", "RQCLN4L44P")
ISSUER_ID = os.environ.get("ASC_ISSUER_ID", "0d412083-c458-42d8-b76d-44cf17f8c9a0")

BUNDLE_ID = os.environ.get("BUNDLE_ID", "com.hikuzawa.garagenote")
PROFILE_NAME = os.environ.get("PROFILE_NAME", "garage-note app store")


def token():
    with open(KEY_PATH, encoding="utf-8") as f:
        private_key = f.read()
    now = int(time.time())
    return jwt.encode(
        {"iss": ISSUER_ID, "iat": now, "exp": now + 1200, "aud": "appstoreconnect-v1"},
        private_key,
        algorithm="ES256",
        headers={"kid": KEY_ID, "typ": "JWT"},
    )


def call(tok, path, payload=None):
    req = urllib.request.Request(
        f"https://api.appstoreconnect.apple.com{path}",
        data=json.dumps(payload).encode() if payload else None,
        headers={
            "Authorization": f"Bearer {tok}",
            "Content-Type": "application/json",
        },
        method="POST" if payload else "GET",
    )
    with urllib.request.urlopen(req, timeout=30) as res:
        return json.loads(res.read())


def main():
    tok = token()

    # 対象のバンドルIDを探す
    bundles = call(tok, "/v1/bundleIds?limit=200")["data"]
    target = next(
        (b for b in bundles if b["attributes"]["identifier"] == BUNDLE_ID), None
    )
    if target is None:
        sys.exit(f"バンドルIDが見つかりません: {BUNDLE_ID}")
    print(f"バンドルID: {BUNDLE_ID} (id={target['id']})")

    # 既にプロファイルがあれば作らない
    for p in call(tok, "/v1/profiles?limit=200&include=bundleId")["data"]:
        if p["attributes"]["profileType"] != "IOS_APP_STORE":
            continue
        rel = p.get("relationships", {}).get("bundleId", {}).get("data") or {}
        if rel.get("id") == target["id"]:
            print(f"既に存在します: {p['attributes']['name']}")
            return

    # 配布証明書を選ぶ。Codemagic が作ったものが最新にあるはず。
    certs = [
        c
        for c in call(tok, "/v1/certificates?limit=50")["data"]
        if c["attributes"]["certificateType"] in ("DISTRIBUTION", "IOS_DISTRIBUTION")
    ]
    if not certs:
        sys.exit("配布用の証明書がありません")
    certs.sort(key=lambda c: c["attributes"].get("expirationDate", ""), reverse=True)

    print("\n配布証明書:")
    for c in certs:
        a = c["attributes"]
        print(f"  {a.get('displayName')}  期限:{a.get('expirationDate','')[:10]}  id={c['id']}")

    try:
        created = call(
            tok,
            "/v1/profiles",
            {
                "data": {
                    "type": "profiles",
                    "attributes": {
                        "name": PROFILE_NAME,
                        "profileType": "IOS_APP_STORE",
                    },
                    "relationships": {
                        "bundleId": {
                            "data": {"type": "bundleIds", "id": target["id"]}
                        },
                        # App Store 配布は全ての配布証明書を紐づけておけば、
                        # どの証明書で署名しても通る。
                        "certificates": {
                            "data": [
                                {"type": "certificates", "id": c["id"]} for c in certs
                            ]
                        },
                    },
                }
            },
        )
    except urllib.error.HTTPError as e:
        print(f"\n作成に失敗: HTTP {e.code}")
        print(e.read().decode("utf-8", "replace")[:600])
        sys.exit(1)

    a = created["data"]["attributes"]
    print(f"\n作成しました: {a['name']} / {a['profileType']} / {a['profileState']}")
    print("→ Codemagic の Code signing identities > iOS provisioning profiles で")
    print("   「Fetch profiles」を実行すると取り込めます。")


if __name__ == "__main__":
    main()
