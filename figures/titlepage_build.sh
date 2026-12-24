#!/bin/sh
# Build the title page artwork: vector drawing (titlepage.lua, driven by titlepage.tex with \ARTONLY)
# -> titlepage_art.png at 600 dpi.  The book uses titlepage_art.png and titlepage_lettering.tex
# directly.  Intermediate files go to a scratch directory; pass "check" to also build the standalone
# title page there (titlepage.pdf) for viewing.
set -e
src="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"
cp "$src/titlepage.lua" "$src/titlepage.tex" "$src/titlepage_lettering.tex" "$tmp/"
cd "$tmp"
for i in 1 2; do lualatex -interaction=nonstopmode -jobname=art '\def\ARTONLY{}\input{titlepage}' > /dev/null; done
# A5 is 3496.06 x 4960.63 px at 600 dpi: crop to whole pixels, else the rounded-up last column and row
# are only partly covered by the page and rasterise nearly white
pdftoppm -r 600 -W 3496 -H 4960 -png -singlefile art.pdf "$src/titlepage_art"
# reduce to a 256-color palette: a third of the size, no visible difference
pngquant --quality 80-95 --speed 1 --force --output "$src/titlepage_art.png" "$src/titlepage_art.png"
if [ "$1" = check ]; then
  cp "$src/titlepage_art.png" .
  for i in 1 2; do lualatex -interaction=nonstopmode titlepage.tex > /dev/null; done
  echo "$tmp/titlepage.pdf"
fi
