#!/usr/bin/env python3
"""Aggregate MAG-quality evidence TSV files into TSV and Markdown."""

from __future__ import annotations

import argparse
import csv
from pathlib import Path

FIELDS = [
    "sample", "assembler", "bin_id", "assembly_status", "coverage_status",
    "binning_status", "completeness_pct", "contamination_pct", "taxonomy_status",
    "taxonomy_lineage", "strain_heterogeneity", "release_status", "note"
]


def read_rows(paths: list[Path]) -> list[dict[str, str]]:
    rows: list[dict[str, str]] = []
    for path in sorted(paths, key=lambda p: p.name):
        with path.open(newline="", encoding="utf-8") as handle:
            reader = csv.DictReader(handle, delimiter="\t")
            missing = set(FIELDS) - set(reader.fieldnames or [])
            if missing:
                raise ValueError(f"{path} is missing columns: {', '.join(sorted(missing))}")
            rows.extend({field: (row.get(field) or "").strip() for field in FIELDS} for row in reader)
    return sorted(rows, key=lambda row: (row["sample"], row["assembler"], row["bin_id"]))


def write_tsv(path: Path, rows: list[dict[str, str]]) -> None:
    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=FIELDS, delimiter="\t")
        writer.writeheader()
        writer.writerows(rows)


def write_markdown(path: Path, rows: list[dict[str, str]]) -> None:
    columns = ["sample", "assembler", "bin_id", "assembly_status", "coverage_status", "binning_status", "completeness_pct", "contamination_pct", "taxonomy_status", "taxonomy_lineage", "strain_heterogeneity", "release_status"]
    with path.open("w", encoding="utf-8") as handle:
        handle.write("# MAG workbench summary\n\n")
        handle.write("Completeness, contamination, taxonomy, coverage, and binning are independent evidence axes. `STUB` and `MISSING_EVIDENCE` are explicit states; they are not numeric zeros.\n\n")
        handle.write("| " + " | ".join(columns) + " |\n")
        handle.write("| " + " | ".join("---" for _ in columns) + " |\n")
        for row in rows:
            handle.write("| " + " | ".join(row[column].replace("|", "\\|") for column in columns) + " |\n")
        handle.write("\n## Interpretation guardrails\n\n")
        handle.write("A MAG is not a finished genome merely because its completeness is high. Contamination, coverage, strain heterogeneity, taxonomy confidence, source contigs, and database release must be reviewed together.\n")
        for row in rows:
            handle.write(f"\n- **{row['sample']} / {row['assembler']} / {row['bin_id']}**: {row['note']}\n")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("metrics", nargs="+", type=Path)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--markdown", required=True, type=Path)
    args = parser.parse_args()
    rows = read_rows(args.metrics)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.markdown.parent.mkdir(parents=True, exist_ok=True)
    write_tsv(args.output, rows)
    write_markdown(args.markdown, rows)
    print(f"Wrote {len(rows)} MAG rows")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
