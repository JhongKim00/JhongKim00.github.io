#!/bin/sh
# 빌드된 _site의 CV 페이지를 assets/Jaehong_Kim_CV.pdf로 만든다. GitHub에서는 자동 실행(.github/workflows/cv.yml).
# 로컬: bundle exec jekyll build && sh scripts/cv_pdf.sh
cd "$(dirname "$0")/.." || exit 1
[ -f _site/cv/index.html ] || { echo "_site/cv가 없습니다. 먼저 사이트를 빌드하세요."; exit 1; }
CHROME=${CHROME:-$(command -v google-chrome || echo "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome")}
PORT=${PORT:-4179}; tmp=$(mktemp -d); out=assets/Jaehong_Kim_CV.pdf
python3 -m http.server "$PORT" --bind 127.0.0.1 --directory _site >/dev/null 2>&1 & server=$!
trap 'kill $server; wait $server 2>/dev/null; rm -rf "$tmp"' EXIT
sleep 2
"$CHROME" --headless --disable-gpu --no-first-run --user-data-dir="$tmp/profile" --no-pdf-header-footer \
  --virtual-time-budget=5000 --print-to-pdf="$tmp/cv.pdf" "http://127.0.0.1:$PORT/cv/" >"$tmp/log" 2>&1 &
chrome=$!; i=0
while kill -0 $chrome 2>/dev/null && [ $i -lt 60 ]; do sleep 1; i=$((i + 1)); done
kill $chrome 2>/dev/null
[ "$(head -c 4 "$tmp/cv.pdf" 2>/dev/null)" = "%PDF" ] || { echo "PDF 생성 실패"; cat "$tmp/log"; exit 1; }
cp "$tmp/cv.pdf" "$out" && echo "저장: $out"
