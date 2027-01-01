"""Compare all four extracted BNE campaign endings with their source text table."""

import argparse
import struct
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("data", type=Path, help="wartool output folder")
    parser.add_argument("--encoding", default="cp1252", choices=("cp1252", "cp1251"))
    args = parser.parse_args()
    campaigns = args.data / "campaigns"
    table = (campaigns / "all-victories").read_bytes()
    count, *offsets = struct.unpack_from("<5H", table)
    if count != 4 or offsets[0] != 10 or offsets != sorted(offsets):
        raise SystemExit("Unexpected campaign ending table")
    for name, pos in zip(("human", "orc", "human-exp", "orc-exp"), offsets):
        raw, end, _ = table[pos:].partition(b"\0")
        if not raw or not end:
            raise SystemExit(f"Missing {name} ending in source table")
        path = campaigns / name / "victory.txt"
        if not path.is_file() or path.read_bytes() != raw.decode(args.encoding).encode("utf-8"):
            raise SystemExit(f"Missing or mismatched {name} ending")
    print("Checked all four Battle.net campaign endings")


if __name__ == "__main__":
    main()
