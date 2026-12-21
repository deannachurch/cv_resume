"""Strip Paperpile `keywords` fields and tag resume entries.

Usage: python3 tools/bib_clean.py dmc_bibliography.bib KEY [KEY ...]
Rewrites the file in place. Entries named on the command line get
`keywords = {resume}`. Run again after pasting in new Paperpile entries.
"""
import re
import sys


def clean(text, resume_keys):
    def quotes(s):
        return s.count('"') - s.count('\\"')

    out, mode, depth = [], None, 0  # mode: None, "quote" or "brace"
    for line in text.splitlines(keepends=True):
        if mode is None and re.match(r"\s*keywords\s*=", line):
            value = line.split("=", 1)[1].strip()
            # value is "..." or {...}; may span lines
            if value.startswith('"'):
                mode = "quote" if quotes(value) % 2 == 1 else None
            elif value.startswith("{"):
                depth = value.count("{") - value.count("}")
                mode = "brace" if depth > 0 else None
            continue
        if mode == "quote":
            if quotes(line) % 2 == 1:
                mode = None
            continue
        if mode == "brace":
            depth += line.count("{") - line.count("}")
            if depth <= 0:
                mode = None
            continue
        out.append(line)
        m = re.match(r"@\w+\{([^,]+),", line)
        if m and m.group(1) in resume_keys:
            out.append("  keywords = {resume},\n")
    text = "".join(out)
    # a removed last field can leave "...,\n}" -> fine for biber; tidy anyway
    return re.sub(r",(\s*\n\})", r"\1", text)


if __name__ == "__main__":
    path, keys = sys.argv[1], set(sys.argv[2:])
    with open(path, encoding="utf-8") as f:
        text = f.read()
    with open(path, "w", encoding="utf-8") as f:
        f.write(clean(text, keys))
