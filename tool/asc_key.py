# -*- coding: utf-8 -*-
"""App Store Connect の APIキーを取り出す。

**1Password から読むのが本筋。** 以前はGoogleドライブ上の `.p8` を
絶対パスで直接読んでいたが、フォルダを整理するたびにパスが壊れて
`FileNotFoundError` になった（しかもエラーの日本語が文字化けして原因が分かりにくい）。

探す順番:
  1. 環境変数 ASC_PRIVATE_KEY（CIはこれを使う）
  2. 1Password の op://release-secrets/app-store-connect-api-key
  3. 環境変数 ASC_KEY_PATH で指定されたファイル
  4. 既知の場所にある .p8（最後の手段。いずれ消す）

クラウド環境（Codespaces など）で 2 を使うには、`op` を入れたうえで
環境変数 OP_SERVICE_ACCOUNT_TOKEN を渡す。渡せないなら 1 を使う。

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

# 移行前に使っていた場所。まだ残っている環境のための保険。
_LEGACY_PATHS = [
    r"G:\マイドライブ\01_仕事・事業\事業\dev\document\appledeveloper\AuthKey_RQCLN4L44P.p8",
    os.path.join(os.path.expanduser("~"), ".appstoreconnect", "AuthKey_RQCLN4L44P.p8"),
]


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
        candidates = []
        if os.environ.get("ASC_KEY_PATH"):
            candidates.append(os.environ["ASC_KEY_PATH"])
        candidates += _LEGACY_PATHS
        for path in candidates:
            if path and os.path.isfile(path):
                with open(path, encoding="utf-8") as f:
                    private_key = f.read()
                source = path
                break

    if not private_key:
        raise SystemExit(
            "App Store Connect のAPIキーを取り出せませんでした。\n"
            f"  1Password: {OP_REF}/private_key が読めるか確認する\n"
            "  （op read で試す。認証が要るなら .config/op/README.md を見る）\n"
            "  または環境変数 ASC_PRIVATE_KEY / ASC_KEY_PATH を指定する。"
        )

    if not key_id or not issuer_id:
        raise SystemExit(
            "Key ID / Issuer ID を取り出せませんでした。\n"
            f"  1Password: {OP_REF} の key_id / issuer_id を確認する\n"
            "  または環境変数 ASC_KEY_ID / ASC_ISSUER_ID を指定する。"
        )

    # どこから読んだかだけ出す（鍵そのものは出さない）
    print(f"[APIキー: {source} から読み込み / Key ID {key_id}]")
    return private_key, key_id, issuer_id
