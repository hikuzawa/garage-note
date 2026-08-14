"""GarageNote のアプリアイコン候補をまとめて生成する。

使い方:
    python tool/make_icons.py                  # 候補を全部作って一覧画像も出す
    python tool/make_icons.py --apply B        # 選んだ案を assets/icon/ に確定

4倍の解像度で描いてから縮小してアンチエイリアスをかける。
アイコンは小さく表示されるので、一覧画像には 64px の見え方も並べる。
形が潰れて見えないものは、どれだけ凝っていても使えない。
"""

from __future__ import annotations

import argparse
import math
import os

from PIL import Image, ImageDraw, ImageFont

S = 1024          # 出力サイズ
F = 4             # 描画倍率
W = S * F
CX = CY = W / 2
U = W / 1000.0    # ローカル単位（-500..500 で1辺）

OUT_DIR = os.path.join("assets", "icon", "variants")
FINAL_DIR = os.path.join("assets", "icon")

CLEAR = (0, 0, 0, 0)
WHITE = (255, 255, 255)

# 配色。背景は上→下のグラデーション。
PALETTES = {
    "blue": {
        "top": (44, 95, 141),      # #2C5F8D テーマのシード色
        "bottom": (24, 58, 90),
        "main": WHITE,
        "accent": (255, 138, 61),  # #FF8A3D 「間もなく」の色
    },
    "charcoal": {
        "top": (49, 58, 68),
        "bottom": (28, 34, 40),
        "main": WHITE,
        "accent": (255, 138, 61),
    },
    "amber": {
        "top": (255, 152, 74),
        "bottom": (233, 108, 30),
        "main": WHITE,
        "accent": (26, 62, 96),
    },
}


# --- 描画のための小道具 -------------------------------------------------------


def xy(x, y):
    return (CX + x * U, CY + y * U)


def box(x0, y0, x1, y1):
    return [xy(x0, y0), xy(x1, y1)]


def circle(d, cx, cy, r, fill):
    d.ellipse(box(cx - r, cy - r, cx + r, cy + r), fill=fill)


def rrect(d, x0, y0, x1, y1, r, fill):
    d.rounded_rectangle(box(x0, y0, x1, y1), radius=r * U, fill=fill)


def poly(d, points, fill):
    d.polygon([xy(x, y) for x, y in points], fill=fill)


def ring(d, cx, cy, r, width, fill, start, end):
    """円弧。PIL の角度は3時方向が0度で時計回り。"""
    d.arc(
        box(cx - r, cy - r, cx + r, cy + r),
        start=start,
        end=end,
        fill=fill,
        width=int(width * U),
    )


def radial_line(d, cx, cy, angle_deg, r0, r1, width, fill):
    a = math.radians(angle_deg)
    d.line(
        [
            xy(cx + math.cos(a) * r0, cy + math.sin(a) * r0),
            xy(cx + math.cos(a) * r1, cy + math.sin(a) * r1),
        ],
        fill=fill,
        width=int(width * U),
    )


def load_font(size_units):
    for name in ("arialbd.ttf", "segoeuib.ttf"):
        path = os.path.join("C:\\Windows\\Fonts", name)
        if os.path.exists(path):
            return ImageFont.truetype(path, int(size_units * U))
    return ImageFont.load_default()


def gradient(pal):
    img = Image.new("RGB", (1, W), pal["top"])
    px = img.load()
    for y in range(W):
        t = y / (W - 1)
        px[0, y] = tuple(
            round(pal["top"][i] + (pal["bottom"][i] - pal["top"][i]) * t)
            for i in range(3)
        )
    return img.resize((W, W), Image.NEAREST).convert("RGBA")


# --- 部品 ---------------------------------------------------------------------


def car_side(d, cx, cy, s, main, window, hub):
    """側面から見た車。s は倍率（1.0 で全幅500単位）。"""

    def p(x, y):
        return (cx + x * s, cy + y * s)

    poly(d, [p(-150, -40), p(-95, -150), p(105, -150), p(170, -40)], main)
    rrect(d, *p(-250, -45), *p(250, 75), 52 * s, main)
    poly(d, [p(-128, -52), p(-88, -125), p(-12, -125), p(-12, -52)], window)
    poly(d, [p(14, -52), p(14, -125), p(98, -125), p(146, -52)], window)
    for wx in (-140, 140):
        circle(d, *p(wx, 75), 78 * s, main)
        circle(d, *p(wx, 75), 32 * s, hub)


def alert_badge(d, cx, cy, r, pal, ring_color):
    """お知らせを表す丸。白い形と重なるので縁を切る。"""
    circle(d, cx, cy, r * 1.14, ring_color)
    circle(d, cx, cy, r, pal["accent"])
    bar = r * 0.20
    rrect(d, cx - bar, cy - r * 0.50, cx + bar, cy + r * 0.14, bar, WHITE)
    circle(d, cx, cy + r * 0.36, r * 0.17, WHITE)


# --- 案 -----------------------------------------------------------------------


def design_a(d, pal):
    """A: 車（横）＋お知らせ。今のアイコン。"""
    car_side(d, 0, 30, 1.30, pal["main"], pal["top"], pal["bottom"])
    alert_badge(d, 255, -190, 128, pal, pal["top"])


def design_b(d, pal):
    """B: メーター。走行距離と燃費を扱うアプリらしさ。"""
    r = 300
    ring(d, 0, 40, r, 62, pal["main"], 165, 375)
    for a in (165, 207, 249, 291, 333, 375):
        radial_line(d, 0, 40, a, r - 100, r - 62, 26, pal["main"])
    # 針
    a = math.radians(300)
    tip = (math.cos(a) * (r - 70), 40 + math.sin(a) * (r - 70))
    n = (-math.sin(a) * 42, math.cos(a) * 42)
    poly(
        d,
        [tip, (n[0], 40 + n[1]), (-n[0], 40 - n[1])],
        pal["accent"],
    )
    circle(d, 0, 40, 62, pal["main"])
    circle(d, 0, 40, 26, pal["bottom"])


def design_c(d, pal):
    """C: 車（正面）。左右対称でいちばん力強い。"""
    main, win, acc = pal["main"], pal["top"], pal["accent"]
    poly(d, [(-195, -215), (195, -215), (255, -55), (-255, -55)], main)
    poly(d, [(-160, -180), (160, -180), (205, -75), (-205, -75)], win)
    rrect(d, -305, -70, 305, 120, 56, main)
    rrect(d, -258, -18, -150, 42, 26, acc)
    rrect(d, 150, -18, 258, 42, 26, acc)
    rrect(d, -95, 28, 95, 78, 22, win)
    for wx in (-232, 232):
        rrect(d, wx - 46, 108, wx + 46, 178, 24, main)


def design_d(d, pal):
    """D: レンチ。整備そのもの。"""
    layer = Image.new("RGBA", (W, W), CLEAR)
    ld = ImageDraw.Draw(layer)
    main = pal["main"]

    rrect(ld, -46, -70, 46, 300, 46, main)
    circle(ld, 0, -160, 132, main)
    circle(ld, 0, -160, 62, CLEAR)
    poly(ld, [(-62, -260), (62, -260), (62, -150), (-62, -150)], CLEAR)

    rotated = layer.rotate(-38, resample=Image.BICUBIC, center=(CX, CY))
    return rotated


def design_e(d, pal):
    """E: メーターの中に車。期限と走行距離の両方を表す。"""
    r = 320
    ring(d, 0, 60, r, 52, pal["main"], 170, 370)
    for a in (170, 210, 250, 290, 330, 370):
        radial_line(d, 0, 60, a, r - 88, r - 52, 22, pal["accent"])
    car_side(d, 0, 60, 0.86, pal["main"], pal["top"], pal["bottom"])


def design_f(d, pal):
    """F: 頭文字。形に頼らないので小さくても読める。"""
    font = load_font(560)
    text = "G"
    bbox = d.textbbox((0, 0), text, font=font)
    d.text(
        (CX - (bbox[0] + bbox[2]) / 2, CY - (bbox[1] + bbox[3]) / 2 - 10 * U),
        text,
        font=font,
        fill=pal["main"],
    )
    circle(d, 210, 190, 78, pal["accent"])


def design_g(d, pal):
    """G: カレンダー＋車。期限管理であることを前に出す。

    小さく表示すると要素が混み合って潰れやすいので、
    カレンダーを画面いっぱいまで広げ、中の車を大きく単純にしてある。
    リングは細いと 44px で消えるため太めにする。
    """
    main, acc, bg = pal["main"], pal["accent"], pal["top"]

    # 本体（白）
    rrect(d, -330, -205, 330, 290, 62, main)
    # 見出し（オレンジ）。角丸を上だけにするため2つ重ねる。
    rrect(d, -330, -205, 330, -75, 62, acc)
    rrect(d, -330, -135, 330, -75, 0, acc)
    # 綴じリング。細いと小さいときに消えるので太く短く。
    for rx in (-180, 180):
        rrect(d, rx - 32, -278, rx + 32, -150, 32, main)
        rrect(d, rx - 16, -262, rx + 16, -166, 16, bg)

    # 中の車。窓とホイールは白のままにして、輪郭で車と分かるようにする。
    car_side(d, 0, 108, 1.02, bg, main, main)


DESIGNS = {
    "A": ("車（横）＋お知らせ", design_a, "blue"),
    "B": ("メーター", design_b, "blue"),
    "C": ("車（正面）", design_c, "blue"),
    "D": ("レンチ", design_d, "blue"),
    "E": ("メーター＋車", design_e, "blue"),
    "F": ("頭文字 G", design_f, "blue"),
    "G": ("カレンダー＋車", design_g, "blue"),
    "H": ("車（正面）チャコール", design_c, "charcoal"),
    "I": ("車（横）オレンジ", design_a, "amber"),
}


# --- 生成 ---------------------------------------------------------------------


def render(key, with_background=True):
    name, fn, pal_name = DESIGNS[key]
    pal = dict(PALETTES[pal_name])
    if not with_background:
        # 前景だけのときは、背景レイヤーの色が透けるように抜く。
        pal["top"] = CLEAR
        pal["bottom"] = CLEAR

    img = gradient(pal) if with_background else Image.new("RGBA", (W, W), CLEAR)
    d = ImageDraw.Draw(img)
    result = fn(d, pal)
    if result is not None:  # レンチのように回転が要る案
        img = Image.alpha_composite(img, result)

    out = img.resize((S, S), Image.LANCZOS)
    return out if with_background else fit_to_safe_zone(out)


def fit_to_safe_zone(img, diameter_ratio=0.66):
    """Android アダプティブの安全円（中央66%）に収める。

    端末ごとに切り取られる形が違うので、どの形でも欠けないのは
    中央の円の内側だけ。座標を手で調整すると簡単にはみ出すため、
    描いたあとに実際の範囲を測って合わせる。
    """
    bbox = img.getbbox()
    if bbox is None:
        return img
    content = img.crop(bbox)
    w, h = content.size
    half_diag = (w * w + h * h) ** 0.5 / 2
    limit = img.size[0] * diameter_ratio / 2
    if half_diag > limit:
        k = limit / half_diag
        content = content.resize((round(w * k), round(h * k)), Image.LANCZOS)
    out = Image.new("RGBA", img.size, CLEAR)
    out.paste(
        content,
        ((img.size[0] - content.size[0]) // 2, (img.size[1] - content.size[1]) // 2),
        content,
    )
    return out


def contact_sheet(images):
    """候補の一覧。ホーム画面での実寸に近い見え方も並べる。

    アイコンは小さく表示される。大きく見て良くても 44px で潰れる案は使えない。
    """
    art, side, gap, label_h, pad = 240, 80, 14, 44, 26
    cols = 3
    cell_w = art + gap + side
    cell_h = art + label_h
    rows = (len(images) + cols - 1) // cols

    sheet = Image.new(
        "RGB",
        (pad + cols * (cell_w + pad), pad + rows * (cell_h + pad)),
        (245, 246, 248),
    )
    d = ImageDraw.Draw(sheet)

    try:
        font = ImageFont.truetype("C:\\Windows\\Fonts\\meiryob.ttc", 21)
        small = ImageFont.truetype("C:\\Windows\\Fonts\\meiryo.ttc", 15)
    except OSError:
        font = small = ImageFont.load_default()

    for i, (key, name, img) in enumerate(images):
        r, c = divmod(i, cols)
        x = pad + c * (cell_w + pad)
        y = pad + r * (cell_h + pad)

        sheet.paste(img.resize((art, art), Image.LANCZOS), (x, y))

        sx = x + art + gap
        for j, px in enumerate((64, 44)):
            sheet.paste(img.resize((px, px), Image.LANCZOS), (sx, y + j * 78 + 4))
        d.text((sx, y + 152), "実際の\n大きさ", font=small, fill=(130, 138, 146))

        d.text((x, y + art + 12), f"{key}. {name}", font=font, fill=(20, 24, 28))

    return sheet


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apply", help="この案を assets/icon/ に確定する（例: C）")
    args = ap.parse_args()

    if args.apply:
        key = args.apply.upper()
        if key not in DESIGNS:
            raise SystemExit(f"不明な案: {key}（{'/'.join(DESIGNS)} から選ぶ）")
        os.makedirs(FINAL_DIR, exist_ok=True)
        render(key, True).convert("RGB").save(os.path.join(FINAL_DIR, "app_icon.png"))
        render(key, False).save(os.path.join(FINAL_DIR, "app_icon_foreground.png"))
        print(f"{key}（{DESIGNS[key][0]}）を確定しました。")
        print("次に実行: dart run flutter_launcher_icons")
        return

    os.makedirs(OUT_DIR, exist_ok=True)
    made = []
    for key, (name, _, _) in DESIGNS.items():
        img = render(key, True)
        img.convert("RGB").save(os.path.join(OUT_DIR, f"icon_{key}.png"))
        made.append((key, name, img))
        print(f"  {key}. {name}")

    sheet = contact_sheet(made)
    sheet.save(os.path.join(OUT_DIR, "_一覧.png"))
    print(f"\n一覧: {os.path.join(OUT_DIR, '_一覧.png')}")


if __name__ == "__main__":
    main()
