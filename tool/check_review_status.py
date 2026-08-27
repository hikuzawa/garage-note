"""App Store の審査ステータスを直接確認する。

ブラウザにログインし直さなくても、審査待ち/却下/承認済みかが分かる。

使い方:
    python tool/check_review_status.py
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
    r"G:\マイドライブ\01_仕事・事業\事業\dev\document\appledeveloper\AuthKey_RQCLN4L44P.p8",
)
KEY_ID = os.environ.get("ASC_KEY_ID", "RQCLN4L44P")
ISSUER_ID = os.environ.get("ASC_ISSUER_ID", "0d412083-c458-42d8-b76d-44cf17f8c9a0")
APP_ID = os.environ.get("APP_STORE_APPLE_ID", "6801451120")


def call(path):
    with open(KEY_PATH, encoding="utf-8") as f:
        private_key = f.read()
    now = int(time.time())
    tok = jwt.encode(
        {"iss": ISSUER_ID, "iat": now, "exp": now + 1200, "aud": "appstoreconnect-v1"},
        private_key,
        algorithm="ES256",
        headers={"kid": KEY_ID, "typ": "JWT"},
    )
    req = urllib.request.Request(
        f"https://api.appstoreconnect.apple.com{path}",
        headers={"Authorization": f"Bearer {tok}"},
    )
    try:
        with urllib.request.urlopen(req, timeout=30) as res:
            return 200, json.loads(res.read())
    except urllib.error.HTTPError as e:
        return e.code, json.loads(e.read().decode("utf-8", "replace"))


def main():
    status, data = call(
        f"/v1/apps/{APP_ID}/appStoreVersions?limit=5"
        "&fields[appStoreVersions]=versionString,appVersionState,createdDate"
    )
    if status != 200:
        print(f"取得に失敗: HTTP {status}")
        print(data)
        sys.exit(1)

    print("iOSアプリバージョン:")
    for v in data["data"]:
        a = v["attributes"]
        print(f"  {a.get('versionString')}: {a.get('appVersionState')} (作成: {a.get('createdDate')})")

    # appVersionState の目安:
    #   PREPARE_FOR_SUBMISSION       まだ審査に出していない
    #   READY_FOR_REVIEW             提出準備完了（審査キューにはまだ入っていない）
    #   WAITING_FOR_REVIEW           審査待ち
    #   IN_REVIEW                    審査中
    #   REJECTED / METADATA_REJECTED 却下（メールの内容を確認）
    #   PENDING_DEVELOPER_RELEASE    承認済み・手動リリース待ち
    #   READY_FOR_SALE               公開済み


if __name__ == "__main__":
    main()
