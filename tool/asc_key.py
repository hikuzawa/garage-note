# -*- coding: utf-8 -*-
"""App Store Connect の APIキーを取り出す。

**ビルド・配信・審査状況を見るための鍵**（`RQCLN4L44P`）を扱う。
売上・インストール数は Finance 権限の別の鍵が要り、**この2本は交換できない**
（取り違えても /v1/apps などは200を返すので気づきにくい。ANALYTICS.md 参照）。

探す順番:
  1. 環境変数 ASC_PRIVATE_KEY（**クラウドとCIはこれ**）
  2. 1Password の op://release-secrets/app-store-connect-api-key（**手元だけ**）
  3. 環境変数 ASC_KEY_PATH で指定されたファイル

**環境変数を最優先にしてある。** クラウド（Claude Code on the web）からは
1Passwordのドメインに到達できず、`op` を入れることすらできないため、
2は必ず空振りする。1で渡すのが唯一の方法になる。

**既知の場所にある .p8 を探す処理は持たない。** 以前はGoogleドライブ上の
絶対パスを決め打ちしていたが、フォルダを整理するたびに壊れて
`FileNotFoundError` になった（しかもエラーの日本語が文字化けして原因が分かりにくい）。
ファイルから読みたいときは ASC_KEY_PATH で明示する。

鍵の中身は返すだけで、表示・保存はしない。
"""
import os
import shutil
import subprocess

OP_REF = "op://release-secrets/app-store-connect-api-key"

# 1Password CLI の場所。
#
# **PATH から探すのを先にする。** WinGet の絶対パスを決め打ちにしていると、
# Linux のクラウド環境（Codespaces など）で必ず見つからず、黙って
# 「1Passwordが使えない」扱いになる。op はサービスアカウントトークンさえ
# あればどこでも動くので、場所の決め打ちだけが障害だった。
_OP = shutil.which("op") or os.path.join(
    os.environ.get("LOCALAPPDATA", ""), "Microsoft", "WinGet", "Links", "op.exe"
)

# 認証ダイアログを出さないためのトークン置き場（この端末用）。
# クラウドでは環境変数 OP_SERVICE_ACCOUNT_TOKEN を直接渡す。
# 詳しくは C:\Users\81801\.config\op\README.md
_TOKEN_FILE = os.path.join(os.path.expanduser("~"), ".config", "op", "local-dev-token")


def _op_read(field):
    """1Password から1項目読む。読めなければ None。"""
    if not os.path.isfile(_OP):
        return None
    env = dict(os.environ)
    if os.path.isfile(_TOKEN_FILE):
        with open(_TOKEN_FILE, encoding="utf-8") as f:
            env["OP_SERVICE_ACCOUNT_TOKEN"] = f.read().strip()
    try:
        r = subprocess.run(
            [_OP, "read", f"{OP_REF}/{field}"],
            capture_output=True, text=True, encoding="utf-8",
            errors="replace", env=env, timeout=30,
        )
    except Exception:
        return None
    if r.returncode != 0:
        return None
    value = (r.stdout or "").strip()
    return value or None


def _missing_message(missing):
    """何をどこに設定すればよいかを具体的に出す。"""
    return (
        "App Store Connect のAPIキーを取り出せませんでした。\n"
        f"  足りないもの: {', '.join(missing)}\n"
        "\n"
        "  【クラウド（Claude Code on the web）の場合】\n"
        "  1Passwordには到達できないので、環境変数で渡すしかない。\n"
        "  claude.ai/code の環境設定に次を登録する:\n"
        "    ASC_PRIVATE_KEY … .p8 の中身をそのまま（-----BEGIN PRIVATE KEY----- から）\n"
        "    ASC_KEY_ID      … ビルド・配信・審査状況用のキーID\n"
        "    ASC_ISSUER_ID   … Issuer ID\n"
        "  値は 1Password の release-secrets Vault からコピーする。\n"
        "\n"
        "  【手元（Windows）の場合】\n"
        f"  1Password の {OP_REF} が読めるか確認する。\n"
        f"    op read {OP_REF}/private_key\n"
        "  認証が要るなら .config/op/README.md を見る。\n"
        "\n"
        "  ファイルから読ませたいときは ASC_KEY_PATH に .p8 のパスを指定する。"
    )


def load():
    """(private_key, key_id, issuer_id) を返す。見つからなければ例外。"""
    key_id = os.environ.get("ASC_KEY_ID") or _op_read("key_id")
    issuer_id = os.environ.get("ASC_ISSUER_ID") or _op_read("issuer_id")

    private_key = os.environ.get("ASC_PRIVATE_KEY")
    source = "環境変数 ASC_PRIVATE_KEY"

    if not private_key:
        private_key = _op_read("private_key")
        source = "1Password"

    if not private_key:
        path = os.environ.get("ASC_KEY_PATH")
        if path and os.path.isfile(path):
            with open(path, encoding="utf-8") as f:
                private_key = f.read()
            source = path

    missing = []
    if not private_key:
        missing.append("ASC_PRIVATE_KEY")
    if not key_id:
        missing.append("ASC_KEY_ID")
    if not issuer_id:
        missing.append("ASC_ISSUER_ID")

    # **空のまま先に進まない。** 空文字で通すと、ずっと後になって
    # 「401が返る」「署名できない」という分かりにくい形で失敗する。
    if missing:
        raise SystemExit(_missing_message(missing))

    # どこから読んだかだけ出す（鍵そのものは出さない）
    print(f"[APIキー: {source} から読み込み / Key ID {key_id}]")
    return private_key, key_id, issuer_id
