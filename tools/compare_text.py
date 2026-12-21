"""Check that each PDF's text matches its Hagins source, in order.

Usage: python3 -I tools/compare_text.py build/text
(make check runs it after pdftotext has written build/text/<name>.txt)

How it works
- The source .docx is converted to text with macOS `textutil`.
- Both texts are reduced to lowercase letters and digits only, so line breaks,
  hyphenation, dashes, quotes and letterspacing don't matter.
- Every source segment (line, or tab-separated cell) must appear in the PDF,
  in source order. Missing segments fail the check.
- PDF text not covered by any source segment is listed as "extra", so
  additions and reordering are visible. Extras listed in ALLOWED_EXTRA
  (approved changes, see CHANGES.md) are not reported.
"""
import os
import re
import subprocess
import sys

HAGINS = os.path.join(os.path.dirname(__file__), "..", "..", "Hagins_updates")

# Approved wording changes, applied to the source before comparing (CHANGES.md)
SUBSTITUTIONS = [
    ("Human Frontiers Postdoctoral Fellowship",
     "Human Frontier Science Program Postdoctoral Fellowship"),
]

DOCS = {
    "Church_Deanna_Resume": {
        "source": "DEANNA_CHURCH_UPDATED_RESUME_16.docx",
        # Source segments rendered differently on purpose (CHANGES.md):
        "skip": [
            # line 1 (name + tagline) and the contact line: from facts.tex
            r"^DEANNA M\. CHURCH, PhD",
            r"^Boulder, Colorado, USA \|",
            # publications are generated from the .bib (title case/journals)
            r"^A Next-Generation Human Genome Sequence",
            r"^A General Approach for Detecting Expressed Mutations",
            r"^Evaluation of GRCh38 and De Novo Haploid",
            r"^Lineage-Specific Biology Revealed",
        ],
        "allowed_extra": [
            # header from facts.tex
            "Deanna M. Church, PhD",
            "Genomics & Functional Genomics Executive | Scientific Advisor | Technology & Product Strategy",
            "Boulder, Colorado | (301) 233-2991 | deanna.church@gmail.com | linkedin.com/in/deanna-church",
            # publications from the .bib
            "A next-generation human genome sequence — Science (2022).",
            "A general approach for detecting expressed mutations in AML cells using single cell RNA-sequencing — Nature Communications (2019).",
            "Evaluation of GRCh38 and de novo haploid genome assemblies demonstrates the enduring quality of the reference assembly — Genome Research (2017).",
            "Lineage-specific biology revealed by a finished genome assembly of the mouse — PLoS Biology (2009).",
        ],
    },
}

# Local reordering tolerated (squashed chars, ~3 lines): pdftotext reads
# right-aligned dates after the organization line, and two-column lists
# row by row. Larger moves still fail.
WINDOW = 400

FOOTER = re.compile(r"Deanna M\. Church\s*—\s*p\.\s*\d+\s*of\s*\d+")


def squash(text):
    return re.sub(r"[^a-z0-9]", "", text.lower())


def source_segments(docx, skip):
    txt = subprocess.run(["textutil", "-convert", "txt", "-stdout", docx],
                         capture_output=True, text=True, check=True).stdout
    for old, new in SUBSTITUTIONS:
        txt = txt.replace(old, new)
    segs = []
    for line in txt.splitlines():
        if any(re.search(p, line.strip()) for p in skip):
            continue
        for cell in line.split("\t"):
            if squash(cell):
                segs.append(cell.strip())
    return segs


def check(name, cfg, textdir):
    pdf_txt = open(os.path.join(textdir, name + ".txt"), encoding="utf-8").read()
    pdf_txt = FOOTER.sub(" ", pdf_txt)
    pdf = squash(pdf_txt)
    covered = [False] * len(pdf)
    ok = True
    pos = 0
    for seg in source_segments(os.path.join(HAGINS, cfg["source"]), cfg["skip"]):
        s = squash(seg)
        # first not-yet-matched occurrence at or after pos - WINDOW
        i = pdf.find(s, max(0, pos - WINDOW))
        while i >= 0 and any(covered[i:i + len(s)]):
            i = pdf.find(s, i + 1)
        if i < 0:
            elsewhere = pdf.find(s)
            where = "out of order" if elsewhere >= 0 else "missing"
            print(f"FAIL {name}: {where}: {seg[:90]}")
            ok = False
            continue
        covered[i:i + len(s)] = [True] * len(s)
        pos = max(pos, i + len(s))
    for extra in cfg["allowed_extra"]:
        e = squash(extra)
        i = pdf.find(e)
        if i >= 0 and e:
            covered[i:i + len(e)] = [True] * len(e)
    leftovers = re.findall(r"[^\x00]+", "".join(
        "\x00" if c else ch for ch, c in zip(pdf, covered)))
    leftovers = [l for l in leftovers if len(l) > 2]
    for l in leftovers:
        print(f"FAIL {name}: extra text not in source: {l[:90]}")
        ok = False
    if ok:
        print(f"ok   {name}: text matches source in order")
    return ok


def main(textdir):
    ok = True
    for name, cfg in DOCS.items():
        if os.path.exists(os.path.join(textdir, name + ".txt")):
            ok &= check(name, cfg, textdir)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
