#!/bin/sh
set -e
cd "$(dirname "$0")"
luacheck .
ast-grep scan
find . -name '*.lua' -not -path '*/Libs/*' -not -path './build/*' -exec wc -l {} + | awk -v cap=1000 -v freeze=file-length-freeze.txt '
  BEGIN { while ((getline line < freeze) > 0) { split(line, f, " "); limit["./" f[1]] = f[2] } }
  $2 != "total" { max = ($2 in limit) ? limit[$2] : cap
    if ($1 > max) { printf "%s has %d lines; the limit is %d. Split it by responsibility.\n", $2, $1, max; bad = 1 } }
  END { exit bad }'
toc_numbers=$(awk -F': *' '/^## (Interface|Version):/ { gsub(/\r/, "", $2); n = split($2, v, / *, */); for (i = 1; i <= n; i++) print v[i] }' BarSnap.toc)
[ -n "$toc_numbers" ] || { echo "BarSnap.toc has no ## Version or ## Interface value to check the docs against."; exit 1; }
if printf '%s\n' "$toc_numbers" | grep -rnF -f - --include='*.md' --exclude=CHANGELOG.md --exclude-dir=.git --exclude-dir=build --exclude-dir=release-notes --exclude-dir=plans .; then
  echo "These docs copy the TOC's version or interface number. BarSnap.toc is the one source; drop the copy."
  exit 1
fi
