"""リリース後の数字をまとめて確認する。

ブラウザで App Store Connect を開かなくても、主要な数字を1コマンドで見る。

使い方:
    python tool/check_analytics.py

必要な権限:
    売上・インストール数（salesReports）には **Finance または Sales の役割** を持つ
    APIキーと vendor number が要る。既定のキー（RQCLN4L44P）は権限が足りず 403 になる。
    その場合はアプリの状態だけ表示して、取れないものは理由を出す。

    vendor number は App Store Connect の「支払いと財務レポート」で確認できる8桁の数字。
    環境変数 ASC_VENDOR_NUMBER で渡す。
"""

import gzip
import io
import json
import os
import sys
import time
import urllib.error
import urllib.request
from collections import defaultdict
from datetime import date, timedelta

try:
    import jwt
except ImportError:
    sys.exit("PyJWT が要ります: pip install pyjwt cryptography")

# 売上レポートを読むには Finance/Sales の役割を持つキーが要る。
# ビルド用の RQCLN4L44P では 403 になるため、こちらを既定にしている。
KEY_PATH = os.environ.get(
    "ASC_KEY_PATH",
    r"G:\マイドライブ\99_システム・バックアップ\APIKEY\Apple Connect\AuthKey_B45992L675.p8",
)
KEY_ID = os.environ.get("ASC_KEY_ID", "B45992L675")
ISSUER_ID = os.environ.get("ASC_ISSUER_ID", "0d412083-c458-42d8-b76d-44cf17f8c9a0")
APP_ID = os.environ.get("APP_STORE_APPLE_ID", "6801451120")
VENDOR = os.environ.get("ASC_VENDOR_NUMBER", "93946014")


def token() -> str:
    with open(KEY_PATH, encoding="utf-8") as f:
        private_key = f.read()
    now = int(time.time())
    return jwt.encode(
        {"iss": ISSUER_ID, "iat": now, "exp": now + 1200, "aud": "appstoreconnect-v1"},
        private_key,
        algorithm="ES256",
        headers={"kid": KEY_ID, "typ": "JWT"},
    )


def get_json(path: str):
    req = urllib.request.Request(
        f"https://api.appstoreconnect.apple.com{path}",
        headers={"Authorization": f"Bearer {token()}"},
    )
    try:
        with urllib.request.urlopen(req, timeout=30) as res:
            return 200, json.loads(res.read())
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")[:300]


def get_sales_csv(report_date: str):
    """日次の売上レポート（無料アプリでもインストール数が入る）。"""
    query = (
        "/v1/salesReports"
        "?filter[frequency]=DAILY"
        "&filter[reportSubType]=SUMMARY"
        "&filter[reportType]=SALES"
        f"&filter[vendorNumber]={VENDOR}"
        f"&filter[reportDate]={report_date}"
    )
    req = urllib.request.Request(
        f"https://api.appstoreconnect.apple.com{query}",
        headers={
            "Authorization": f"Bearer {token()}",
            # gzip でしか返らない。Accept を間違えると 406。
            "Accept": "application/a-gzip",
        },
    )
    try:
        with urllib.request.urlopen(req, timeout=30) as res:
            return 200, gzip.decompress(res.read()).decode("utf-8")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")[:200]


def show_app_state() -> None:
    print("=== アプリの状態 ===")
    status, data = get_json(
        f"/v1/apps/{APP_ID}/appStoreVersions?limit=5"
        "&fields[appStoreVersions]=versionString,appVersionState"
    )
    if status != 200:
        print(f"  取得できませんでした（HTTP {status}）")
        return
    for v in data["data"]:
        a = v["attributes"]
        print(f"  {a['versionString']}: {a['appVersionState']}")


def show_builds() -> None:
    print("\n=== TestFlight の最新ビルド ===")
    status, data = get_json(
        f"/v1/builds?filter[app]={APP_ID}&limit=3&sort=-uploadedDate"
        "&fields[builds]=version,processingState,uploadedDate"
    )
    if status != 200:
        print(f"  取得できませんでした（HTTP {status}）")
        return
    for b in data["data"]:
        a = b["attributes"]
        print(f"  ビルド{a['version']}: {a['processingState']} "
              f"({a.get('uploadedDate', '')[:10]})")


def show_reviews() -> None:
    """ユーザーの声。数字より先に読む価値がある。"""
    print("\n=== 最近のレビュー ===")
    status, data = get_json(
        f"/v1/apps/{APP_ID}/customerReviews?limit=10&sort=-createdDate"
    )
    if status != 200:
        print(f"  取得できませんでした（HTTP {status}）")
        return
    reviews = data.get("data", [])
    if not reviews:
        print("  まだレビューはありません。")
        return
    for r in reviews:
        a = r["attributes"]
        stars = "★" * a.get("rating", 0) + "☆" * (5 - a.get("rating", 0))
        print(f"  {stars} {a.get('title', '')}")
        body = (a.get("body") or "").replace("\n", " ")
        print(f"      {body[:120]}")
        print(f"      {a.get('createdDate', '')[:10]} / {a.get('reviewerNickname', '')}")


def show_sales(days: int = 14) -> None:
    print(f"\n=== インストール数（直近{days}日） ===")
    if not VENDOR:
        print("  ASC_VENDOR_NUMBER が未設定のため取得できません。")
        print("  App Store Connect の「支払いと財務レポート」にある8桁の数字を、")
        print("  環境変数 ASC_VENDOR_NUMBER に入れてください。")
        return

    totals = defaultdict(int)
    by_day = {}
    countries = defaultdict(int)
    got_any = False
    denied = False

    for i in range(1, days + 1):
        # 当日ぶんは翌日以降にしか出ないので前日から遡る
        day = (date.today() - timedelta(days=i)).isoformat()
        status, body = get_sales_csv(day)
        if status == 403:
            denied = True
            break
        if status != 200:
            # 404 はその日のレポートがまだ無いだけ。珍しくない。
            continue
        got_any = True
        day_installs = 0
        for line in body.splitlines()[1:]:
            cols = line.split("\t")
            if len(cols) < 13:
                continue
            product_type, units, country = cols[6], cols[7], cols[12]
            try:
                n = int(units)
            except ValueError:
                continue
            totals[product_type] += n
            if product_type == "1F":
                day_installs += n
                countries[country] += n
        by_day[day] = day_installs

    if denied:
        print("  権限が足りません（HTTP 403）。")
        print("  App Store Connect > ユーザーとアクセス > 統合 で、")
        print("  Finance か Sales の役割を持つAPIキーを作って ASC_KEY_ID/ASC_KEY_PATH に指定してください。")
        return
    if not got_any:
        print("  レポートがまだありません（公開直後は数日かかります）。")
        return

    # 1F = 初回ダウンロード、7F = アップデート、IA1 = アプリ内課金
    labels = {"1F": "新規インストール", "7F": "アップデート", "IA1": "アプリ内課金"}
    for code, count in sorted(totals.items()):
        print(f"  {labels.get(code, code)}: {count}")

    if by_day:
        print("\n  日別（新規インストール）:")
        for day in sorted(by_day):
            n = by_day[day]
            # 数が少ないうちは棒グラフの方が増減を掴みやすい
            print(f"    {day}  {'■' * n}{'' if n else '—'} {n}")

    if countries:
        print("\n  国・地域別:")
        for country, n in sorted(countries.items(), key=lambda x: -x[1]):
            print(f"    {country}: {n}")


def main() -> None:
    show_app_state()
    show_builds()
    show_reviews()
    show_sales()
    print("\nヒント: 数字が動かない時期は、レビューと問い合わせの方が改善の材料になる。")


if __name__ == "__main__":
    main()
