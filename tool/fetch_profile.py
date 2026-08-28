# -*- coding: utf-8 -*-
"""App Store Connect から、配布用のプロビジョニングプロファイルを取ってくる。

CI（GitHub Actions）のビルド前に実行する。
プロファイルを秘密情報としてリポジトリやSecretsに置かずに済ませるため、
APIキーで毎回ダウンロードする。

必要な環境変数:
    ASC_KEY_ID / ASC_ISSUER_ID / ASC_PRIVATE_KEY（.p8 の中身）
    BUNDLE_ID（既定 com.hikuzawa.garagenote）

書き出し先:
    ~/Library/MobileDevice/Provisioning Profiles/<UUID>.mobileprovision
    さらに GITHUB_ENV があれば PROFILE_NAME / PROFILE_UUID を渡す。
"""
import base64
import json
import os
import plistlib
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request

import jwt

KEY_ID = os.environ["ASC_KEY_ID"]
ISSUER_ID = os.environ["ASC_ISSUER_ID"]
PRIVATE_KEY = os.environ["ASC_PRIVATE_KEY"]
BUNDLE_ID = os.environ.get("BUNDLE_ID", "com.hikuzawa.garagenote")


def token() -> str:
    now = int(time.time())
    return jwt.encode(
        {"iss": ISSUER_ID, "iat": now, "exp": now + 1200, "aud": "appstoreconnect-v1"},
        PRIVATE_KEY,
        algorithm="ES256",
        headers={"kid": KEY_ID, "typ": "JWT"},
    )


def get(path: str) -> dict:
    req = urllib.request.Request(
        f"https://api.appstoreconnect.apple.com{path}",
        headers={"Authorization": f"Bearer {token()}"},
    )
    try:
        with urllib.request.urlopen(req, timeout=30) as res:
            return json.loads(res.read())
    except urllib.error.HTTPError as e:
        sys.exit(f"App Store Connect API が {e.code} を返しました: "
                 f"{e.read().decode('utf-8', 'replace')[:300]}")


def main() -> None:
    # このバンドルID向けの、App Store 配布プロファイルを探す
    profiles = get("/v1/profiles?limit=200&include=bundleId")["data"]
    included = {}
    for item in get("/v1/profiles?limit=200&include=bundleId").get("included", []):
        included[item["id"]] = item["attributes"]["identifier"]

    target = None
    for p in profiles:
        if p["attributes"]["profileType"] != "IOS_APP_STORE":
            continue
        if p["attributes"]["profileState"] != "ACTIVE":
            continue
        rel = (p.get("relationships", {}).get("bundleId", {}).get("data") or {})
        if included.get(rel.get("id")) == BUNDLE_ID:
            target = p
            break

    if target is None:
        sys.exit(
            f"{BUNDLE_ID} 向けの配布プロファイルが見つかりません。\n"
            "tool/create_profile.py 相当の手順で先に作成してください。"
        )

    attrs = target["attributes"]
    content = base64.b64decode(attrs["profileContent"])
    uuid = attrs["uuid"]
    name = attrs["name"]

    folder = os.path.expanduser("~/Library/MobileDevice/Provisioning Profiles")
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, f"{uuid}.mobileprovision")
    with open(path, "wb") as f:
        f.write(content)

    print(f"プロファイル: {name}")
    print(f"UUID       : {uuid}")
    print(f"期限       : {attrs.get('expirationDate', '')[:10]}")
    print(f"置いた場所 : {path}")

    # 後続のステップ（ExportOptions.plist の生成）へ渡す
    github_env = os.environ.get("GITHUB_ENV")
    if github_env:
        with open(github_env, "a", encoding="utf-8") as f:
            f.write(f"PROFILE_NAME={name}\n")
            f.write(f"PROFILE_UUID={uuid}\n")


if __name__ == "__main__":
    main()
