#!/bin/bash
# Claude Code on the web（クラウドのコンテナ）でセッションが始まるたびに走る。
#
# **クラウドのコンテナには Flutter が入っていない。** しかもコンテナは使い捨てなので、
# 毎回ここで入れ直す必要がある。これが無いと flutter analyze も flutter test も
# 打てず、直したコードを確かめないまま push することになる。
#
# 手元（Windows）では走らせない。$CLAUDE_CODE_REMOTE で判定している。
set -euo pipefail

if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

# 入れる場所。コンテナ内なのでどこでもよいが、リポジトリの外に置く
# （中に置くと git status が汚れる）。
FLUTTER_ROOT="${FLUTTER_ROOT:-/opt/flutter}"

# **バージョンはワークフローから読む。** ここに数字を直接書くと、CIだけ上げた
# ときに黙ってズレる。ズレたまま「テストは通った」と言うのが一番まずい。
WORKFLOW="${CLAUDE_PROJECT_DIR:-$PWD}/.github/workflows/ios-testflight.yml"
FLUTTER_VERSION="$(sed -n 's/^ *FLUTTER_VERSION: *//p' "$WORKFLOW" | head -1)"
if [ -z "$FLUTTER_VERSION" ]; then
  echo "FLUTTER_VERSION をワークフローから読めなかった: $WORKFLOW" >&2
  exit 1
fi

ARCHIVE="flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/${ARCHIVE}"

# 何度走っても壊れないように、既に同じバージョンが入っていれば取得しない。
#
# **判定には自前の目印を使う。** SDKの中の `version` ファイルを見ていたことが
# あるが、**最近のFlutterにはこのファイルが無い**（`bin/cache/flutter.version.json`
# に移った）。そのため判定が毎回外れ、導入済みでも1.5GBを取り直していた。
# しかも「速く終わるはず」と思い込むと気づけない（実測して初めて分かった）。
# 自前の目印なら、SDK側の都合が変わっても壊れない。
MARKER="$FLUTTER_ROOT/.installed-flutter-version"

if [ -x "$FLUTTER_ROOT/bin/flutter" ] && \
   [ "$(cat "$MARKER" 2>/dev/null)" = "$FLUTTER_VERSION" ]; then
  echo "Flutter $FLUTTER_VERSION は導入済み（取得しない）"
else
  echo "Flutter $FLUTTER_VERSION を取得している（1.5GBほど。1分ほどかかる）"
  rm -rf "$FLUTTER_ROOT"
  mkdir -p "$(dirname "$FLUTTER_ROOT")"
  tmp="$(mktemp -d)"
  curl -fsSL --retry 3 --retry-delay 5 -o "$tmp/$ARCHIVE" "$URL"
  tar -xJf "$tmp/$ARCHIVE" -C "$tmp"
  mv "$tmp/flutter" "$FLUTTER_ROOT"
  rm -rf "$tmp"
  # **取得しきってから目印を書く。** 途中で落ちた場合に「導入済み」と
  # 誤認すると、壊れたSDKを使い続けることになる。
  echo "$FLUTTER_VERSION" > "$MARKER"
fi

# **safe.directory を通しておく。** コンテナでは root で動くため、これが無いと
# flutter が自分のリポジトリを "dubious ownership" と言って起動に失敗する。
git config --global --add safe.directory "$FLUTTER_ROOT" 2>/dev/null || true
git config --global --add safe.directory "${CLAUDE_PROJECT_DIR:-$PWD}" 2>/dev/null || true

export PATH="$FLUTTER_ROOT/bin:$PATH"

# このセッションの以降のコマンドにも PATH を効かせる。
if [ -n "${CLAUDE_ENV_FILE:-}" ]; then
  echo "export PATH=\"$FLUTTER_ROOT/bin:\$PATH\"" >> "$CLAUDE_ENV_FILE"
fi

cd "${CLAUDE_PROJECT_DIR:-$PWD}"
flutter --version | head -1
flutter pub get

# App Store Connect の確認スクリプト（tool/*.py）が使う PyJWT を直しておく。
#
# **コンテナに最初から入っている Debian 版の cryptography は壊れている。**
# import jwt した瞬間に pyo3_runtime.PanicException で落ちる（import cryptography
# だけなら通るので気づきにくい）。PyPI から入れ直すと直る。
# --ignore-installed が要る。無いと「Debianが入れたので消せない」で失敗する。
if ! python3 -c "import jwt" >/dev/null 2>&1; then
  echo "PyJWT / cryptography を入れ直している"
  python3 -m pip install --quiet --break-system-packages --ignore-installed \
    "pyjwt>=2.8" "cryptography>=42" || echo "  （失敗した。tool/*.py は動かないかもしれない）" >&2
fi

echo "準備完了: flutter analyze / flutter test が打てる"
