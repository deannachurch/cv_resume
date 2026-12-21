#!/usr/bin/env bash
# Verify built PDFs: page limits, embedded fonts, overfull boxes, page images.
# Usage (via make check): conda run -n cvbuild bash tools/check.sh build
set -u
OUT=${1:-build}
fail=0

# max pages per document (US Letter; Hagins originals were US Legal; 0 = no limit)
limit() {
  case "$1" in
    *_Resume.pdf) echo 5 ;;
    *_ExecutiveBio.pdf) echo 1 ;;
    *_BoardValueProposition.pdf) echo 5 ;;
    *) echo 0 ;;
  esac
}

mkdir -p "$OUT/pages" "$OUT/text"
for pdf in "$OUT"/Church_Deanna_*.pdf; do
  name=$(basename "$pdf" .pdf)
  pages=$(pdfinfo "$pdf" | awk '/^Pages:/{print $2}')
  max=$(limit "$pdf")
  if [ "$max" -gt 0 ] && [ "$pages" -gt "$max" ]; then
    echo "FAIL $name: $pages pages > limit $max"; fail=1
  else
    echo "ok   $name: $pages pages (limit ${max/#0/none})"
  fi

  # pdffonts: column "emb" must be yes for every font
  notemb=$(pdffonts "$pdf" | awk 'NR>2 && $(NF-4)!="yes"')
  if [ -n "$notemb" ]; then echo "FAIL $name: fonts not embedded:"; echo "$notemb"; fail=1
  else echo "ok   $name: all fonts embedded"; fi

  log="$OUT/$name.log"
  if [ -f "$log" ] && grep -q "Overfull" "$log"; then
    echo "FAIL $name: overfull boxes:"; grep "Overfull" "$log"; fail=1
  else echo "ok   $name: no overfull boxes"; fi

  pdftotext -layout "$pdf" "$OUT/text/$name.txt"
  pdftoppm -r 80 -png "$pdf" "$OUT/pages/$name"
done

# Text vs source comparison (added in phase 2)
if [ -f tools/compare_text.py ]; then
  python3 -I tools/compare_text.py "$OUT/text" || fail=1
fi

exit $fail
