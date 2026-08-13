"""GarageNote のアプリアイコンを生成する。

4倍の解像度で描いてから縮小してアンチエイリアスをかける。

出力:
  assets/icon/app_icon.png            1024x1024 背景あり（iOS / Web / 旧Android）
  assets/icon/app_icon_foreground.png 1024x1024 前景のみ（Android アダプティブ）

Android のアダプティブアイコンは外周が端末ごとの形に切り取られるため、
前景は中央の安全領域（直径66%程度）に収める。
"""

import os
import sys

from PIL import Image, ImageDraw

S = 1024
F = 4
W = S * F

BG_TOP = (44, 95, 141)      # #2C5F8D  テーマのシード色
BG_BOTTOM = (24, 58, 90)
CAR = (255, 255, 255)
ACCENT = (255, 138, 61)     # #FF8A3D  「間もなく」の色
CLEAR = (0, 0, 0, 0)

# 車のローカル座標での大きさ（下の draw_car と対応）
CAR_HALF_W = 250
CAR_TOP = -150
CAR_BOTTOM = 153


def gradient_background():
    img = Image.new("RGB", (1, W), BG_TOP)
    px = img.load()
    for y in range(W):
        t = y / (W - 1)
        px[0, y] = tuple(
            round(BG_TOP[i] + (BG_BOTTOM[i] - BG_TOP[i]) * t) for i in range(3)
        )
    return img.resize((W, W), Image.NEAREST).convert("RGBA")


def draw_car(draw, cx, cy, s, hollow):
    """側面から見た車。小さく表示しても潰れないよう塊で見せる。

    [hollow] が True のとき、窓とホイールを透明で抜く。
    アダプティブアイコンでは背景レイヤーの色を透けさせるため。
    """
    window = CLEAR if hollow else BG_TOP
    hub = CLEAR if hollow else BG_BOTTOM

    def p(x, y):
        return (cx + x * s, cy + y * s)

    # キャビン
    draw.polygon([p(-150, -40), p(-95, CAR_TOP), p(105, CAR_TOP), p(170, -40)], fill=CAR)
    # ボディ
    draw.rounded_rectangle([p(-CAR_HALF_W, -45), p(CAR_HALF_W, 75)], radius=52 * s, fill=CAR)
    # 窓（前後2枚。間に柱を残す）
    draw.polygon([p(-128, -52), p(-88, -125), p(-12, -125), p(-12, -52)], fill=window)
    draw.polygon([p(14, -52), p(14, -125), p(98, -125), p(146, -52)], fill=window)
    # タイヤ
    for wx in (-140, 140):
        draw.ellipse([p(wx - 78, -3), p(wx + 78, CAR_BOTTOM)], fill=CAR)
        draw.ellipse([p(wx - 32, 43), p(wx + 32, 107)], fill=hub)


def draw_badge(draw, cx, cy, r, ring):
    """交換時期のお知らせを表す丸。

    白い車と重なるので、背景色のリングで縁を切る。
    """
    if ring:
        pad = r * 0.14
        draw.ellipse([cx - r - pad, cy - r - pad, cx + r + pad, cy + r + pad], fill=BG_TOP)
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=ACCENT)

    bar = r * 0.20
    draw.rounded_rectangle(
        [cx - bar, cy - r * 0.50, cx + bar, cy + r * 0.14], radius=bar, fill=CAR
    )
    dot = r * 0.17
    draw.ellipse([cx - dot, cy + r * 0.36 - dot, cx + dot, cy + r * 0.36 + dot], fill=CAR)


def fit_to_safe_zone(img, diameter_ratio=0.66):
    """描画内容を、中央の安全領域の円に収まるよう縮小して中央に置き直す。

    Android のアダプティブアイコンは端末ごとの形（円・角丸など）に
    切り取られる。どの形でも欠けないのは中央の直径66%の円の内側だけ。
    手で座標を調整すると計算違いで簡単にはみ出すので、
    描いたあとに実際の範囲から測って合わせる。
    """
    bbox = img.getbbox()
    if bbox is None:
        return img

    content = img.crop(bbox)
    w, h = content.size
    size = img.size[0]

    # 内容を囲む矩形の対角線の半分が、安全円の半径を超えないようにする。
    half_diagonal = (w * w + h * h) ** 0.5 / 2
    limit = size * diameter_ratio / 2
    if half_diagonal > limit:
        k = limit / half_diagonal
        content = content.resize((max(1, round(w * k)), max(1, round(h * k))), Image.LANCZOS)

    out = Image.new("RGBA", img.size, CLEAR)
    out.paste(
        content,
        ((size - content.size[0]) // 2, (size - content.size[1]) // 2),
        content,
    )
    return out


def build(with_background):
    img = gradient_background() if with_background else Image.new("RGBA", (W, W), CLEAR)
    draw = ImageDraw.Draw(img)

    if with_background:
        # 画面いっぱいに近い大きさで、はっきり車と分かる大きさにする。
        s = F * 1.30
        cy = W * 0.605
        badge = (W * 0.755, W * 0.315, W * 0.125)
    else:
        # アダプティブは外周が削られるので一回り小さく。
        s = F * 0.98
        cy = W * 0.545
        badge = (W * 0.695, W * 0.335, W * 0.095)

    draw_car(draw, W / 2, cy, s, hollow=not with_background)
    draw_badge(draw, badge[0], badge[1], badge[2], ring=True)

    out = img.resize((S, S), Image.LANCZOS)
    return out if with_background else fit_to_safe_zone(out)


if __name__ == "__main__":
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    build(True).convert("RGB").save(os.path.join(out, "app_icon.png"))
    build(False).save(os.path.join(out, "app_icon_foreground.png"))
    print("生成しました:", out)
