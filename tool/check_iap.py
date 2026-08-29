# -*- coding: utf-8 -*-
"""アプリ内課金の設定（価格・基準地域・Sandboxテスター）を確認する。

TestFlight で「ドル表記になる」「購入で設定アプリに飛ばされる」ときに、
アプリ側の問題かストア設定の問題かを切り分けるために使う。

    python tool/check_iap.py
"""

import io
import sys

sys.path.insert(0, "tool")
if hasattr(sys.stdout, "buffer"):
    sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding="utf-8", errors="replace")

from check_review_status import call  # noqa: E402

APP_ID = "6801451120"


def main() -> None:
    status, data = call(f"/v1/apps/{APP_ID}/inAppPurchasesV2?limit=20")
    if status != 200:
        sys.exit(f"商品一覧を取得できませんでした（HTTP {status}）: {data}")

    products = data.get("data", [])
    print(f"=== アプリ内課金 {len(products)}件 ===")
    for product in products:
        attrs = product["attributes"]
        print(f"\n  {attrs.get('name')}  ({attrs.get('productId')})")
        print(f"    種別: {attrs.get('inAppPurchaseType')}   状態: {attrs.get('state')}")

        schedule_status, schedule = call(
            f"/v2/inAppPurchases/{product['id']}/iapPriceSchedule"
            "?include=manualPrices,baseTerritory"
        )
        if schedule_status != 200:
            print(f"    価格を取得できませんでした（HTTP {schedule_status}）")
            continue

        for item in schedule.get("included", []):
            if item["type"] == "territories":
                # 基準地域の通貨がそのまま「元の価格」になる。
                print(f"    基準地域: {item['id']}")

    # Sandboxテスターが0人だと、購入時に iOS が設定アプリへ誘導する。
    # アプリの不具合と紛らわしいので必ず一緒に見る。
    tester_status, testers = call("/v2/sandboxTesters?limit=50")
    print("\n=== Sandboxテスター ===")
    if tester_status != 200:
        print(f"  取得できませんでした（HTTP {tester_status}）")
        return

    rows = testers.get("data", [])
    if not rows:
        print("  0人。**購入を押すと設定アプリに飛ばされます。**")
        print("  App Store Connect → ユーザーとアクセス → Sandbox → テスター で作成し、")
        print("  地域を「日本」にすること（米国にすると価格がドル表記になる）。")
        return

    for row in rows:
        a = row["attributes"]
        print(f"  {a.get('firstName', '')} {a.get('lastName', '')}  地域: {a.get('territory')}")


if __name__ == "__main__":
    main()
