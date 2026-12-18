#!/usr/bin/env bash

# Always run from the repository root, wherever this script is invoked from
cd "$(dirname "$0")/.." || exit 1

# 1st step: activate the virtual environment
if [ ! -f "documentation-builder/bin/activate" ]; then
    echo "Virtual environment not found. Creating..."
    scripts/create_venv.sh
    echo "Virtual environment created: OK"
fi
source documentation-builder/bin/activate

# Check if dependencies are installed
python3 -c "import enchant; print(enchant.list_languages())" | grep "en"
spelling_dict=$?
if [ $spelling_dict -ne 0 ]; then
    echo "Could not find myspell-en dictionary."
    echo "Please, install package myspell-en"
    deactivate
    exit 1
fi

#make clean
make -b html spelling
# -E: force a fresh Sphinx environment for the latex pass so that the
# sphinxcontrib-youtube directives re-run and download their thumbnails
# (reusing the pickled env from the html pass skips directive execution,
# leaving build/latex/_video_thumbnail/ empty and the PDF build broken).
# LATEXOPTS: run pdflatex in nonstopmode so recoverable errors do not
# abort the build waiting for terminal input.
# LATEXMKOPTS=-f: defensive, keep rerunning pdflatex to convergence even
# if it exits nonzero on a recoverable error (historically two "Missing $
# inserted" from a raw notebook cell, since fixed); without it latexmk
# stops after one pass and all cross-references remain unresolved in the
# PDF.
LATEXOPTS='-interaction=nonstopmode' LATEXMKOPTS='-f' make latexpdf SPHINXOPTS='-E'

# End step: deactivate environment
deactivate
