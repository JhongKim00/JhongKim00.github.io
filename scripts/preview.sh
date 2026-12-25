#!/bin/sh
# 로컬 미리보기: sh scripts/preview.sh  →  http://localhost:4000
cd "$(dirname "$0")/.." || exit 1
export LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8
if ! bundle check >/dev/null 2>&1; then
  RUBYOPT="-r$PWD/scripts/sdk_headers.rb" bundle install --jobs 4 || exit 1
fi
[ "$1" = "--install-only" ] && exit 0
exec bundle exec jekyll serve --port "${PORT:-4000}" "$@"
