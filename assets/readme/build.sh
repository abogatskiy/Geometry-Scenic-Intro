#!/bin/sh
# Regenerate the README images in assets/readme from the book's sources:
#   banner.jpg  -- banner.tex: the title page artwork and lettering, cropped to 2:1;
#   *.png       -- gallery tiles: the figures listed in FIGS below (tile:part:figure, the figure being found
#                  in parts/<part>.tex by its \input{figures/<figure>}), compiled with tex/preamble.sty,
#                  cropped and centred on white 900x600 tiles (white, so that the black line art stays visible in dark mode).
# Needs lualatex, pdfcrop, pdftoppm, sips (macOS) and python3 with Pillow.
set -e
dir="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$dir/../.." && pwd)"
tmp="$(mktemp -d)"
FIGS="caustics:classical_geom:ellipsoid_caustic morse_torus:classical_geom:morse_torus
rigid_body:classical_geom:rigid_body maximal_torus:classical_geom:maximal_torus
root_systems:classical_geom:roots_rank_two alcoves:classical_geom:roots_alcoves
crosscap:topology:crosscap helicoid:structures1:helicoid hyperbolic_plane:structures1:poincare"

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
    name, part, figure = fig.split(':')
    s = open(f'{root}/parts/{part}.tex').read()
    tag = '\\input{figures/' + figure + '}'
    assert s.count(tag) == 1, f'{fig}: {tag} does not occur exactly once'
    pos = s.index(tag)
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
