"""Check language selection on a clean wartool extraction of Battle.net data."""

import argparse
import re
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("data", type=Path, help="wartool output folder")
    parser.add_argument("--expect", choices=("western", "russian"), required=True)
    parser.add_argument("--briefing", type=Path, help="optional UTF-8 reference for the first human briefing")
    parser.add_argument("--voice", type=Path, help="optional local replacement for the first human voice")
    args = parser.parse_args()
    config = (args.data / "scripts" / "wc2-config.lua").read_text(encoding="utf-8")
    for flag, value in (("bne", True), ("russian_data", args.expect == "russian")):
        entries = re.findall(rf"^wargus\.{flag}\s*=\s*(true|false)\b", config, re.M)
        if entries != [str(value).lower()]:
            raise SystemExit(f"Unexpected setting for wargus.{flag}")
    human = args.data / "campaigns" / "human"
    if args.briefing:
        reference = args.briefing.read_text(encoding="utf-8").rstrip("\r\n")
        actual = (human / "level01h.txt").read_bytes().split(b"\0", 1)[0].decode("utf-8")
        if actual != reference:
            raise SystemExit("Unexpected briefing text or encoding")
    if args.voice and (human / "level01h-intro1.wav").read_bytes() != args.voice.read_bytes():
        raise SystemExit("Missing or changed local voice override")
    print(f"Checked Battle.net language selection ({args.expect})")


if __name__ == "__main__":
    main()
