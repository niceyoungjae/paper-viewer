#!/bin/bash
# 논문 뷰어 (맥). 처음 한 번은 필요한 것을 설치하고, 다음부터는 바로 켠다.
# 관리자 암호가 필요 없고, 설치한 것은 아래 BASE 폴더에만 들어간다(Claude Code는 공식 위치에 설치된다).
ROOT="$(cd "$(dirname "$0")" && pwd -P)"
BASE="$HOME/Library/Application Support/paper-viewer"
PY="$BASE/venv/bin/python"
MUPDF=1.27.2.2
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

step() { printf '\n\033[36m%s\033[0m\n' "$1"; }
die()  { printf '\n\033[31m%s\033[0m\n고친 뒤 다시 실행하면 이어서 됩니다.\n' "$1"; exit 1; }

# 받은 설치 파일이 온전할 때만 실행한다
fetch() {
  curl -fsSL --retry 2 --connect-timeout 20 "$1" -o "$2" || die "인터넷에서 $1 을 받지 못했습니다. 연결을 확인해 주세요."
}

[ -f "$ROOT/app/server.py" ] || die "이 파일 옆에 'app' 폴더가 없습니다. 압축을 푼 폴더를 통째로 두고 그 안에서 실행해 주세요."
mkdir -p "$BASE" || die "$BASE 폴더를 만들지 못했습니다."

if ! "$PY" -c "import sys, fitz; sys.exit(fitz.VersionBind != '$MUPDF')" >/dev/null 2>&1; then
  step '[1/3] 파이썬과 PDF 부품 설치 (처음 한 번, 1~2분)'
  export UV_PYTHON_INSTALL_DIR="$BASE/python" UV_CACHE_DIR="$BASE/cache"
  if [ ! -x "$BASE/bin/uv" ]; then
    fetch https://astral.sh/uv/install.sh "$BASE/uv-install.sh"
    UV_UNMANAGED_INSTALL="$BASE/bin" sh "$BASE/uv-install.sh" || die '설치 도구(uv)를 설치하지 못했습니다.'
  fi
  "$BASE/bin/uv" venv --no-config --clear --python-preference only-managed --python 3.13 "$BASE/venv" || die '파이썬을 설치하지 못했습니다.'
  "$BASE/bin/uv" pip install --no-config --python "$PY" "pymupdf==$MUPDF" || die 'PDF 부품을 설치하지 못했습니다.'
  "$PY" -c 'import fitz' || die 'PDF 부품이 이 맥에서 실행되지 않습니다. macOS 버전을 확인해 주세요.'
fi

if ! command -v claude >/dev/null 2>&1; then
  step '[2/3] Claude Code 설치 (공식 설치 파일)'
  fetch https://claude.ai/install.sh "$BASE/claude-install.sh"
  bash "$BASE/claude-install.sh" || die 'Claude Code를 설치하지 못했습니다.'
  hash -r
  command -v claude >/dev/null 2>&1 || die 'Claude Code 설치가 끝나지 않았습니다.'
fi

if ! claude auth status >/dev/null 2>&1 </dev/null; then
  step '[3/3] Claude Code에 아직 로그인되어 있지 않습니다'
  echo '새 터미널 창에서 아래 명령을 한 번 실행해 주세요.'
  echo '    claude auth login'
  echo '로그인하지 않아도 논문은 볼 수 있고, 번역과 설명만 안 됩니다.'
fi

# 다음부터 두 번 눌러 켤 수 있게 바탕화면에 실행 파일을 만든다
LINK="$HOME/Desktop/paper-viewer.command"
OLDLINK="$HOME/Desktop/논문뷰어.command"      # 예전 버전이 만든 이름
if [ ! -e "$LINK" ] && grep -q '자동으로 만들어진 파일' "$OLDLINK" 2>/dev/null; then mv "$OLDLINK" "$LINK"; fi
if [ -d "$HOME/Desktop" ] && [ "$ROOT" != "$HOME/Desktop" ]; then
  WANT="$(printf '#!/bin/bash\n# 논문 뷰어 실행 (자동으로 만들어진 파일)\nexec bash %q "$@"' "$ROOT/paper-viewer.command")"
  # 새로 받은 폴더라면 전에 쓰던 폴더의 기록과 논문을 가져온다. 예전 폴더는 그대로 둔다
  OLD=''
  if grep -q '자동으로 만들어진 파일' "$LINK" 2>/dev/null; then
    OLD="$(eval "printf '%s' $(sed -n 's/^exec bash \(.*\) "\$@"$/\1/p' "$LINK")")"; OLD="${OLD%/*}"
  fi
  OLDAPP="$OLD/app"; [ -d "$OLDAPP/records" ] || OLDAPP="$OLD/논문뷰어"      # 예전 버전은 폴더 이름이 한글이다
  if [ -n "$OLD" ] && [ "$OLD" != "$ROOT" ] && { [ -d "$OLDAPP/records" ] || [ -d "$OLDAPP/기록" ]; }; then
    "$PY" -X utf8 "$ROOT/app/server.py" --bring "$OLDAPP" || die "예전 폴더($OLD)의 기록을 가져오지 못했습니다. 예전 폴더는 그대로 있습니다."
    for f in "$OLD"/*.pdf; do [ -f "$f" ] && [ ! -e "$ROOT/${f##*/}" ] && cp -p "$f" "$ROOT/"; done
    echo '예전 폴더의 번역·메모 기록을 가져왔습니다.'
  fi
  if [ ! -e "$LINK" ] || { grep -q '자동으로 만들어진 파일' "$LINK" 2>/dev/null && [ "$(cat "$LINK")" != "$WANT" ]; }; then
    printf '%s\n' "$WANT" > "$LINK" && chmod +x "$LINK" && echo '바탕화면에 paper-viewer.command를 만들었습니다. 다음부터는 그걸 두 번 누르면 켜집니다.'
  fi
fi

exec "$PY" -X utf8 "$ROOT/app/server.py" "$@"
