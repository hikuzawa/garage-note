"""TestFlight にビルドが届いているか確認する。

Codemagic のログが読めないときでも、Apple 側の実データで判断できる。

使い方:
    python tool/check_testflight.py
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

# 鍵は 1Password から読む（tool/asc_key.py）。
# 以前はGoogleドライブの絶対パスを直接持っていたが、フォルダを
# 整理するたびにパスが壊れて動かなくなっていた。
PRIVATE_KEY, KEY_ID, ISSUER_ID = asc_key.load()
APP_ID = os.environ.get("APP_STORE_APPLE_ID", "6801451120")


def call(path):
    now = int(time.time())
    tok = jwt.encode(
        {"iss": ISSUER_ID, "iat": now, "exp": now + 1200, "aud": "appstoreconnect-v1"},
        PRIVATE_KEY,
        algorithm="ES256",
        headers={"kid": KEY_ID, "typ": "JWT"},
    )
    req = urllib.request.Request(
        f"https://api.appstoreconnect.apple.com{path}",
        headers={"Authorization": f"Bearer {tok}"},
    )
    with urllib.request.urlopen(req, timeout=30) as res:
        return json.loads(res.read())


def main():
    try:
        builds = call(
            f"/v1/builds?filter[app]={APP_ID}&limit=20&sort=-uploadedDate"
        )["data"]
    except urllib.error.HTTPError as e:
        print(f"取得に失敗: HTTP {e.code}")
        print(e.read().decode("utf-8", "replace")[:400])
        sys.exit(1)

    if not builds:
        print("TestFlight にビルドはまだ届いていません。")
        return

    print(f"届いているビルド: {len(builds)}件\n")
    for b in builds:
        a = b["attributes"]
        print(f"  ビルド番号 : {a.get('version')}")
        print(f"  状態       : {a.get('processingState')}")
        print(f"  アップロード: {a.get('uploadedDate')}")
        print(f"  有効期限   : {a.get('expirationDate')}")
        print()

    latest = builds[0]["attributes"]
    state = latest.get("processingState")
    if state == "PROCESSING":
        print("→ Apple 側で処理中です。10〜30分ほどで完了します。")
    elif state == "VALID":
        print("→ 配信可能です。TestFlight の内部テスターに追加すればインストールできます。")
    elif state in ("FAILED", "INVALID"):
        print("→ 処理に失敗しています。App Store Connect の TestFlight タブで理由を確認してください。")


if __name__ == "__main__":
    main()
