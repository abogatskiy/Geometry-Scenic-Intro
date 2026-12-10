#!/bin/sh
# Regenerate the README images in assets/readme from the book's sources:
#   banner.jpg  -- banner.tex: the title page artwork and lettering, cropped to 2:1;
#   *.png       -- gallery tiles: the figures listed in FIGS below, extracted from parts/*.tex (by the
#                  line of their \input{figures/...}), compiled with tex/preamble.sty, cropped and centred
#                  on white 900x600 tiles (white, so that the black line art stays visible in dark mode).
# Needs lualatex, pdfcrop, pdftoppm, sips (macOS) and python3 with Pillow.
set -e
dir="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$dir/../.." && pwd)"
tmp="$(mktemp -d)"
FIGS="caustics:classical_geom:1664 morse_torus:classical_geom:2733 rigid_body:classical_geom:6606
maximal_torus:classical_geom:7392 root_systems:classical_geom:8278 alcoves:classical_geom:8522
crosscap:topology:3698 helicoid:structures1:12822 hyperbolic_plane:structures1:13791"

# banner
cp "$dir/banner.tex" "$root/figures/titlepage_lettering.tex" "$root/figures/titlepage_art.png" "$tmp/"
(cd "$tmp" && for i in 1 2; do lualatex -interaction=nonstopmode banner.tex > /dev/null; done
 pdftoppm -r 275 -png -singlefile banner.pdf banner
 sips -s format jpeg -s formatOptions 84 banner.png --out "$dir/banner.jpg" > /dev/null)

# gallery
python3 - "$root" "$tmp" $FIGS <<'PY'
import re, sys
root, tmp, figs = sys.argv[1], sys.argv[2], sys.argv[3:]
out = open(f'{tmp}/gallery.tex', 'w')
out.write('\\documentclass[english,a5paper]{book}\n\\usepackage{tex/preamble}\n\\pagestyle{empty}\n\\begin{document}\n')
for fig in figs:
    name, part, line = fig.split(':')
    s = open(f'{root}/parts/{part}.tex').read()
    pos = sum(len(x) + 1 for x in s.split('\n')[:int(line) - 1])
    assert '\\input{figures/' in s[pos:s.find('\n', pos)], f'{fig}: no figure input on this line'
    b, e = s.rfind('\\begin{figure', 0, pos), s.find('\\end{figure}', pos)
    body = s[s.find('\n', b) + 1:e]
    while (i := body.find('\\caption')) != -1:          # drop the caption, braces balanced
        k, d = body.find('{', i), 0
        while True:
            d += {'{': 1, '}': -1}.get(body[k], 0)
            if d == 0: break
            k += 1
        body = body[:i] + body[k + 1:]
    body = re.sub(r'\\label\{[^}]*\}', '', body)
    out.write(f'\\begin{{center}}\n{body}\n\\end{{center}}\n\\clearpage\n')
out.write('\\end{document}\n')
PY
(cd "$tmp" && TEXINPUTS="$root//:" lualatex -interaction=nonstopmode gallery.tex > /dev/null
 pdfcrop --margins 8 gallery.pdf crop.pdf > /dev/null)
python3 - "$tmp" "$dir" $FIGS <<'PY'
import subprocess, sys
from PIL import Image
tmp, dir, figs = sys.argv[1], sys.argv[2], sys.argv[3:]
W, H, P = 900, 600, 40
for page, fig in enumerate(figs, 1):
    name = fig.split(':')[0]
    subprocess.run(['pdftoppm', '-r', '300', '-png', '-singlefile', '-f', str(page), '-l', str(page),
                    f'{tmp}/crop.pdf', f'{tmp}/{name}'], check=True)
    im = Image.open(f'{tmp}/{name}.png').convert('RGB')
    im.thumbnail((W - 2 * P, H - 2 * P), Image.LANCZOS)
    tile = Image.new('RGB', (W, H), 'white')
    tile.paste(im, ((W - im.width) // 2, (H - im.height) // 2))
    tile.save(f'{dir}/{name}.png', optimize=True)
PY
rm -rf "$tmp"
