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

import asc_key

try:
    import jwt
except ImportError:
    sys.exit("PyJWT が要ります: pip install pyjwt cryptography")

# 秘密鍵はリポジトリに置かない。環境変数で場所を差し替えられるようにしておく。
# 鍵は 1Password から読む（tool/asc_key.py）。
# 以前はGoogleドライブの絶対パスを直接持っていたが、フォルダを
# 整理するたびにパスが壊れて動かなくなっていた。
PRIVATE_KEY, KEY_ID, ISSUER_ID = asc_key.load()
def make_token():
    now = int(time.time())
    return jwt.encode(
        {
            "iss": ISSUER_ID,
            "iat": now,
            "exp": now + 20 * 60,  # App Store Connect の上限は20分
            "aud": "appstoreconnect-v1",
        },
        PRIVATE_KEY,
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
