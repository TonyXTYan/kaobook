#!/usr/bin/env python3
"""Check that every margin note of margin-notes.pdf is next to its line.

Usage: python3 tests/margin-notes.py [tests/margin-notes.pdf]
Needs pdftotext, which is part of poppler.
"""
import re
import subprocess
import sys

TOLERANCE = 1.5  # points

pdf = sys.argv[1] if len(sys.argv) > 1 else "tests/margin-notes.pdf"
html = subprocess.run(["pdftotext", "-bbox", pdf, "-"],
                      capture_output=True, text=True, check=True).stdout
word = re.compile(r'yMin="[\d.]+" xMax="[\d.]+" yMax="([\d.]+)">([AN])([a-z]+)')
places = {"A": {}, "N": {}}
page = 0
for line in html.splitlines():
    page += "<page" in line
    match = word.search(line)
    if match:
        places[match[2]][match[3]] = (page, float(match[1]))

failed = 0
for name, (page, height) in places["A"].items():
    note = places["N"].get(name)
    if note is None:
        result = "LOST"
    elif note[0] != page:
        result = f"on page {note[0]} and not {page}"
    elif abs(note[1] - height) > TOLERANCE:
        result = f"{note[1] - height:+.1f} pt from its line"
    else:
        continue
    failed += 1
    print(f"{name}: {result}")
print(f"{len(places['A'])} notes, {failed} wrong")
sys.exit(failed > 0 or not places["A"])
