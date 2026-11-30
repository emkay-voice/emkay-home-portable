#!/usr/bin/env python3
"""Every launcher text is in every language, and every key the launchers use exists."""
import re
import sys
from pathlib import Path

KIT = Path(__file__).resolve().parent.parent / "kit"
LANGS = ["en", "da", "de", "nl", "fr", "es", "it", "pt-br", "pt", "ca", "gl", "eu"]
texts = {}
for line in (KIT / "texts.txt").read_text(encoding="utf-8").splitlines():
    if line.strip() and not line.startswith("#"):
        lang, key, text = line.split("|", 2)
        texts.setdefault(lang, {})[key] = text
bad = 0
for lang in LANGS:
    missing = set(texts["en"]) - set(texts.get(lang, {}))
    if missing:
        print(f"✗ {lang}: no {', '.join(sorted(missing))}"); bad += 1
used = set(re.findall(r'\bSay "(\w+)"', (KIT / "windows/emkay-home.ps1").read_text(encoding="utf-8-sig")))
used |= set(re.findall(r'\bsay (\w+)', (KIT / "unix/emkay-home.sh").read_text()))
for key in sorted(used - set(texts["en"])):
    print(f"✗ no text {key}"); bad += 1
print("✓ texts" if not bad else f"{bad} problem(s)")
sys.exit(bad)
