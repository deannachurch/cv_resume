#!/usr/bin/env bash
# Spell-check the document text (content/*.tex, facts.tex) with hunspell.
# Proper nouns and acronyms that are correct go in tools/words.txt.
# Publications come from the .bib and are not checked here.
# Usage (via make check): conda run -n cvbuild bash tools/spellcheck.sh
set -u
bad=$(for f in content/*.tex facts.tex; do
  hunspell -d en_US -t -p tools/words.txt -l "$f" | sed "s|^|$f: |"
done | sort -u)
if [ -n "$bad" ]; then echo "FAIL spelling (fix, or add to tools/words.txt if correct):"; echo "$bad"; exit 1; fi
echo "ok   spelling: content/*.tex and facts.tex"
