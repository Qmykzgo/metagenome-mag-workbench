# Contributing

## Evidence boundary

This repository is a workflow and evidence harness, not an automatic species-identification or MAG-certification service. Every new tool or route must declare its input types, output schema, version, database release, resource policy, and limitations.

## MAG quality requirements

Completeness, contamination, coverage, taxonomy, strain heterogeneity, and dereplication must remain separate in reports. Missing databases or metrics must be represented as `MISSING_EVIDENCE`; they must not be converted to zero or silently omitted.

## Workflow changes

Use Nextflow DSL2 modules, stable sample identifiers, deterministic aggregation, and stub-safe outputs. Preserve source contigs, mapping/read provenance, bin membership, and assembly identity. Put executor-specific settings in profiles. Do not commit generated work directories, private data, credentials, or third-party binaries.

## Local checks

```bash
python3 scripts/validate_repo.py
python3 scripts/validate_samplesheet.py assets/test-data/samplesheet.csv --check-paths
python3 scripts/summarize_mag.py assets/test-data/mag.fixture.tsv --output /tmp/mag.tsv --markdown /tmp/mag.md
nextflow run main.nf -profile test -stub-run --outdir /tmp/metagenome-mag-results
```

## Public repository safety

The repository is public. Keep fixtures synthetic or redistributable, review database references and tool commands before committing, and never embed patient data or credentials.
