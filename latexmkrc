# latexmk configuration for the book (read automatically from the project root).
# latexmk runs every auxiliary tool itself, once, and only when its input changed:
#  - biber and makeindex (index, .idx -> .ind) are built in; imakeidx is loaded with [noautomatic];
#  - the glossaries (abbreviations .acn -> .acr, main .glo -> .gls) through makeglossaries below,
#    since glossaries-extra is loaded without [automake].

$pdf_mode = 4;    # lualatex

add_cus_dep('glo', 'gls', 0, 'run_makeglossaries');
add_cus_dep('acn', 'acr', 0, 'run_makeglossaries');

sub run_makeglossaries {
    my ($base_name, $path) = fileparse($_[0]);
    my @args = ('-q', $base_name);
    pushd $path;
    my $return = system('makeglossaries', @args);
    popd;
    return $return;
}

push @generated_exts, 'glo', 'gls', 'glg', 'acn', 'acr', 'alg', 'ist';

# auxiliary files go to build/ (the PDF and SyncTeX file stay next to geom_intro.tex); lualatex needs the
# subdirectories of \include'd files to exist there
$aux_dir = 'build';
use File::Path qw(make_path);
make_path("$aux_dir/parts");
