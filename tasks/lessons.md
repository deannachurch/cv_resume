# Lessons

- Source wording is final: never rewrite, shorten or add. Flag conflicts.
- After any scripted edit of the .bib, validate with `biber --tool` and diff
  entries against the previous version (multi-line fields broke a parser once).
- Never use sed to edit LaTeX: `&` in a sed replacement inserts the match. Use Edit or python.
- In .sty files, declare every \newif at top level: an unknown \ifX inside a
  skipped \if block makes its \fi close the outer block (broke the resume).
- Run `make check` on ALL documents after changing shared style/content.
- biber can't run twice at once (shared temp cache): serialize biblatex docs in make.
