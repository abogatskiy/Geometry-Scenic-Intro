<p align="center">
  <a href="https://github.com/abogatskiy/Geometry-Scenic-Intro/releases/latest/download/geom_intro.pdf">
    <img src="assets/readme/banner.jpg" alt="Differential Geometry: a scenic route" width="100%">
  </a>
</p>

<p align="center">
  <a href="https://github.com/abogatskiy/Geometry-Scenic-Intro/releases/latest/download/geom_intro.pdf"><img src="https://img.shields.io/badge/Download-PDF-b31b1b?style=for-the-badge&logo=adobeacrobatreader&logoColor=white" alt="Download the PDF"></a>
  <a href="https://github.com/abogatskiy/Geometry-Scenic-Intro/releases"><img src="https://img.shields.io/github/v/release/abogatskiy/Geometry-Scenic-Intro?style=for-the-badge&label=release&color=4c566a" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/pages-2000%2B-4c566a?style=for-the-badge" alt="Over 2000 pages">
  <a href="https://buymeacoffee.com/abogatskiy"><img src="https://img.shields.io/badge/Buy%20me%20a%20coffee-f5b45a?style=for-the-badge&logo=buymeacoffee&logoColor=black" alt="Buy me a coffee"></a>
</p>

This is an attempt at an intuitive, bottom-up approach to modern differential geometry, covering deep topics in maximum detail with minimal prerequisites. Too often in math education, fundamental concepts are treated as a mere "means to an end" (such as proving an important theorem), so the original motivation behind the introduction of these concepts gets lost, making them very unintuitive and dry. Therefore, "scenic route" in the subtitle refers to the principle: *no sophisticated construction is introduced until it is motivated enough to feel necessary*[^1].

**Prerequisites**: although a short reference section on point set topology is included, it is not comprehensive. Thus, apart from general calculus, some familiarity with basic topology definitely helps. In certain applications and examples, other subjects such as PDEs, complex analysis, or physics will come in handy.

**Reading guidance**: the book is written to be read in order, with each part building on the earlier ones. Still, the parts (Roman numerals) have distinct themes, and you do not need all of the earlier material to start one. For example, if you are broadly familiar with manifolds, bundles and Lie groups (Parts I–III), you can start at Part IV and look back when needed. The chapter guide at the start of the book suggests shorter tracks through it (basic differential geometry, Lie theory, bundles and connections, Cartan geometry, homology and cohomology, gauge theory, ...), along with what each one requires.

## A few pictures from the book

<table>
  <tr>
    <td width="33%"><img src="assets/readme/caustics.png" alt="Geodesics on an ellipsoid and their caustic"></td>
    <td width="33%"><img src="assets/readme/morse_torus.png" alt="Morse theory on a torus"></td>
    <td width="33%"><img src="assets/readme/rigid_body.png" alt="Free rigid body"></td>
  </tr>
  <tr>
    <td align="center"><sub>Geodesics on an ellipsoid crowding along their caustic</sub></td>
    <td align="center"><sub>Morse theory: the height function on a torus</sub></td>
    <td align="center"><sub>The free rigid body: angular momentum on the sphere</sub></td>
  </tr>
  <tr>
    <td><img src="assets/readme/maximal_torus.png" alt="A torus as a quotient of its Lie algebra"></td>
    <td><img src="assets/readme/root_systems.png" alt="The root systems of rank two"></td>
    <td><img src="assets/readme/alcoves.png" alt="The alcoves of SU(3)"></td>
  </tr>
  <tr>
    <td align="center"><sub>A torus as its Lie algebra modulo a lattice</sub></td>
    <td align="center"><sub>The root systems of rank two</sub></td>
    <td align="center"><sub>The alcoves of SU(3)</sub></td>
  </tr>
  <tr>
    <td><img src="assets/readme/crosscap.png" alt="The projective plane from a disk"></td>
    <td><img src="assets/readme/helicoid.png" alt="Helicoid to catenoid"></td>
    <td><img src="assets/readme/hyperbolic_plane.png" alt="Hyperbolic half-plane and disk"></td>
  </tr>
  <tr>
    <td align="center"><sub>The projective plane out of a disk</sub></td>
    <td align="center"><sub>Minimal surfaces from the helicoid to the catenoid</sub></td>
    <td align="center"><sub>Poincaré's half-plane and disk</sub></td>
  </tr>
</table>

## Contents

| Part | Chapters | |
|:--|:--|:-:|
| **I. Basic Geometric Objects** | Category theory · General topology · Manifolds · Covering spaces · Homotopy theory · Lie theory I | ✅ |
| **II. Fiber Bundles and Calculus on Manifolds** | Fiber bundles · Vector bundles · Vector fields and Lie derivatives · Differential forms and integration | ✅ |
| **III. Lie Groups and their Actions** | Lie theory II–III · Group actions on manifolds · Principal and associated bundles | ✅ |
| **IV. Geometric Structures I** | Klein geometry · Differential equations and symmetry · Equivalence problems · Exterior differential systems · Curves and surfaces | ✅ |
| **V. Geometric Structures II** | Connections · Affine structures · Cartan geometry | ✅ |
| **VI. Classical Geometries, from Local to Global** | Riemannian geometry · Complex geometry · Riemann surfaces · Symplectic geometry · Integrable systems · Hamiltonian dynamics · Applications in Lie groups · Geometric quantization | 🚧 |
| **VII. Homology and Cohomology** | Homological algebra · Homology and cohomology of spaces and manifolds (de Rham, Hodge, Morse) · Group and Lie algebra cohomology · Sheaf and Čech cohomology | 🚧 |
| **VIII. Lie Theory** | Structure theory of Lie groups and algebras | 🚧 |
| **IX. Gauge Theory** | Chern–Weil theory · Classification of bundles · Characteristic classes · Clifford algebras and Dirac operators · Index theorems | 🚧 |

✅ written · 🚧 under construction

## Building from source

The book is written in LaTeX and compiled with LuaLaTeX and Biber (`latexmk` with the included `latexmkrc`). The images above are generated from the book's own sources by [`assets/readme/build.sh`](assets/readme/build.sh).

## License

- **Text and figures** (including their LaTeX and TikZ sources, and the PDF): © Alexander Bogatskiy, [Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International](LICENSE) (CC BY-NC-SA 4.0). You may copy, print, translate and modify them for noncommercial purposes, as long as you give credit, indicate changes, and share adaptations under the same license.
- **Macros and build scripts** ([`tex/preamble.sty`](tex/preamble.sty), [`latexmkrc`](latexmkrc), [`assets/readme/build.sh`](assets/readme/build.sh), [`figures/titlepage_build.sh`](figures/titlepage_build.sh)): [CC0 1.0](LICENSE-CC0), to be used without conditions.

**Third-party material is not covered by these licenses** and remains under the terms of its owners:

- Some passages closely follow the sources cited in the book. The licenses above apply only to the author's own contributions, so check the cited source before reusing such a passage.
- `figures/weingarten.pdf` is from D. Pellis, M. Kilian, H. Pottmann, M. Pauly, [*Computational design of Weingarten surfaces*](https://doi.org/10.1145/3450626.3459939), ACM Trans. Graph. 40 (2021).
- [`tex/pzccal.sty`](tex/pzccal.sty) is by Günter Milde, under the LaTeX Project Public License.
- [`tex/custom-numeric-comp2.bbx`](tex/custom-numeric-comp2.bbx) is a modification of biblatex styles by several authors, named in the file.
- A few macros in `tex/preamble.sty` come from TeX StackExchange, as marked there, and are under the Creative Commons license of the original posts.

## Support

If you would like to support the continuing work on this book, consider [buying me a coffee](https://buymeacoffee.com/abogatskiy) ☕

[^1]: I have also referred to this way of thinking as 'autistic', but have since omitted it in the title to prevent misunderstandings. This footnote is meant to serve as an affirmation of neurodivergent modes of thinking that are prevalent but often unrecognized in many areas of science. I believe that neurodivergent people are integral to the scientific pursuit and that their mental well-being demands being recognized and included as such. If nothing else, I hope that this statement will encourage some readers to dive deeper into the beautiful subjects that I tried to assemble in this book in a way that is friendly to those of us who tend to want to understand the essence of common tools before applying them.
