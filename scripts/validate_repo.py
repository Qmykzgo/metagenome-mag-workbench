#!/usr/bin/env python3
"""Validate the metagenome-mag-workbench repository contract."""

from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[1]
MAG_FIELDS = {
    "sample", "assembler", "bin_id", "assembly_status", "coverage_status",
    "binning_status", "completeness_pct", "contamination_pct", "taxonomy_status",
    "taxonomy_lineage", "strain_heterogeneity", "release_status", "note"
}


def read_frontmatter(path: Path) -> dict:
    text = path.read_text(encoding="utf-8")
    match = re.search(r"(?ms)^---\s*\n(.*?)\n---\s*\n", text)
    if not match:
        raise ValueError("missing YAML frontmatter")
    data = yaml.safe_load(match.group(1))
    if not isinstance(data, dict):
        raise ValueError("frontmatter must be a mapping")
    return data


def validate_skill(path: Path) -> list[str]:
    errors: list[str] = []
    skill = path / "SKILL.md"
    guide = path / "usage-guide.md"
    try:
        data = read_frontmatter(skill)
    except (OSError, ValueError, yaml.YAMLError) as exc:
        return [f"{skill}: {exc}"]
    for field in ("name", "description", "tool_type", "primary_tool"):
        if field not in data:
            errors.append(f"{skill}: missing {field}")
    if str(data.get("name", "")) != path.name:
        errors.append(f"{skill}: name does not match directory")
    if not re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", str(data.get("name", ""))):
        errors.append(f"{skill}: name is not kebab-case")
    if "Use when" not in str(data.get("description", "")):
        errors.append(f"{skill}: description lacks Use when trigger")
    if "," in str(data.get("primary_tool", "")):
        errors.append(f"{skill}: primary_tool must be a single value")
    text = skill.read_text(encoding="utf-8")
    if len(text.splitlines()) > 500:
        errors.append(f"{skill}: exceeds 500 lines")
    for heading in ("## Version Compatibility", "## References", "## Related Skills"):
        if heading not in text:
            errors.append(f"{skill}: missing {heading}")
    if guide.exists():
        guide_text = guide.read_text(encoding="utf-8")
        for heading in ("## Overview", "## Prerequisites", "## Quick Start", "## Example Prompts", "## What the Agent Will Do", "## Tips", "## Related Skills"):
            if heading not in guide_text:
                errors.append(f"{guide}: missing {heading}")
    else:
        errors.append(f"{path}: missing usage-guide.md")
    return errors


def validate_manifest() -> list[str]:
    path = ROOT / "openclaw.plugin.json"
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        return [f"{path}: {exc}"]
    errors: list[str] = []
    if not data.get("id") or not data.get("name"):
        errors.append(f"{path}: id and name are required")
    for relative in data.get("skills", []):
        if not (ROOT / relative).is_dir():
            errors.append(f"{path}: missing skill path {relative}")
    return errors


def validate_fixture() -> list[str]:
    path = ROOT / "assets/test-data/mag.fixture.tsv"
    try:
        header = path.read_text(encoding="utf-8").splitlines()[0].split("\t")
    except (OSError, IndexError) as exc:
        return [f"{path}: {exc}"]
    missing = MAG_FIELDS - set(header)
    return [f"{path}: missing columns {sorted(missing)}"] if missing else []


def validate_samplesheet() -> list[str]:
    result = subprocess.run(
        [sys.executable, str(ROOT / "scripts/validate_samplesheet.py"), str(ROOT / "assets/test-data/samplesheet.csv"), "--check-paths"],
        cwd=ROOT, capture_output=True, text=True, check=False
    )
    return [result.stderr.strip()] if result.returncode else []


def main() -> int:
    errors: list[str] = []
    for path in sorted(p for p in (ROOT / "skills").iterdir() if p.is_dir()):
        errors.extend(validate_skill(path))
    errors.extend(validate_manifest())
    errors.extend(validate_fixture())
    errors.extend(validate_samplesheet())
    for relative in ("main.nf", "nextflow.config", "modules/assemble_metaspades.nf", "modules/assemble_metaflye.nf", "modules/map_coverage.nf", "modules/map_long_coverage.nf", "modules/bin_metabat2.nf", "modules/qc_mag.nf", "modules/collect_report.nf", "modules/provenance.nf"):
        if not (ROOT / relative).exists():
            errors.append(f"missing required file: {relative}")
    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        return 1
    print("Repository is valid: skill, MAG schema, sample sheet, and workflow modules checked")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
