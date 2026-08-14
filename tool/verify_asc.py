"""App Store Connect API キーが使えるか確認する。

Codemagic に登録する前にここで通しておけば、
「ビルドが15分回ってから認証エラーで落ちる」という手戻りを防げる。

秘密鍵の中身は一切表示しない。

使い方:
    python tool/verify_asc.py

必要なもの:
    pip install pyjwt cryptography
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

# 秘密鍵はリポジトリに置かない。環境変数で場所を差し替えられるようにしておく。
KEY_PATH = os.environ.get(
    "ASC_KEY_PATH",
    r"G:\マイドライブ\仕事\事業\dev\document\appledeveloper\AuthKey_RQCLN4L44P.p8",
)
KEY_ID = os.environ.get("ASC_KEY_ID", "RQCLN4L44P")
ISSUER_ID = os.environ.get("ASC_ISSUER_ID", "0d412083-c458-42d8-b76d-44cf17f8c9a0")


def make_token():
    with open(KEY_PATH, "r", encoding="utf-8") as f:
        private_key = f.read()

    now = int(time.time())
    return jwt.encode(
        {
            "iss": ISSUER_ID,
            "iat": now,
            "exp": now + 20 * 60,  # App Store Connect の上限は20分
            "aud": "appstoreconnect-v1",
        },
        private_key,
        algorithm="ES256",
        headers={"kid": KEY_ID, "typ": "JWT"},
    )


def call(token, path):
    req = urllib.request.Request(
        f"https://api.appstoreconnect.apple.com{path}",
        headers={"Authorization": f"Bearer {token}"},
    )
    with urllib.request.urlopen(req, timeout=30) as res:
        return json.loads(res.read())


def main():
    if not os.path.exists(KEY_PATH):
        sys.exit(f"秘密鍵が見つかりません: {KEY_PATH}")

    try:
        apps = call(make_token(), "/v1/apps?limit=200")
    except urllib.error.HTTPError as e:
        print(f"認証に失敗しました: HTTP {e.code}")
        print(e.read().decode("utf-8", "replace")[:500])
        sys.exit(1)

    print("認証に成功しました。キーは有効です。\n")

    items = apps.get("data", [])
    if not items:
        print("登録済みのアプリ: なし")
        print("→ App Store Connect でアプリを新規登録する必要があります。")
        return

    print(f"登録済みのアプリ: {len(items)}件\n")
    for app in items:
        a = app["attributes"]
        print(f"  Apple ID   : {app['id']}")
        print(f"  名前       : {a.get('name')}")
        print(f"  バンドルID : {a.get('bundleId')}")
        print()


if __name__ == "__main__":
    main()
