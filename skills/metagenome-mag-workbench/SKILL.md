---
name: metagenome-mag-workbench
description: Plans and interprets reproducible metagenome assembly, coverage-aware binning, MAG quality, and taxonomy workflows. Use when an agent must route community sequencing data, assess completeness and contamination, or explain MAG evidence and provenance gaps.
tool_type: mixed
primary_tool: Nextflow
workflow: true
depends_on:
  - read-qc
  - assembly-qc
  - genome-profiling
qc_checkpoints:
  input: "Sample, read libraries, platform, extraction/provenance, and database context are explicit"
  assembly: "Contig set, assembler parameters, and co-assembly identity are retained"
  bins: "Coverage, source contigs, binning version, and bin FASTA provenance are linked"
  release: "Completeness, contamination, taxonomy, dereplication, and missing evidence are reported together"
---

## Version Compatibility

Reference examples assume Nextflow 24.04+, metaSPAdes 4.0+, metaFlye 2.9+, minimap2 2.28+, samtools 1.20+, MetaBAT2 2.17+, CheckM2 1.0+, GTDB-Tk 2.4+, and a pinned database release.

Before executing a real workflow, verify versions and flags with `<tool> --version` and `<tool> --help`. Preserve tool versions, database identities, parameters, input checksums, and resource settings [1].

# Metagenome/MAG workbench

**Goal:** Produce a reproducible contig-to-MAG evidence chain without treating any single metric as a complete biological conclusion.

**Principle:** assembly, coverage, binning, quality, taxonomy, strain heterogeneity, and dereplication answer different questions and should remain separate in the report.

## Input contract

| Field | Required | Purpose |
|---|---:|---|
| `sample` | yes | Stable unit across all process branches |
| `reads1` | yes | Primary short-read input |
| `reads2` | recommended | Paired-end mate for short-read assembly |
| `long_reads` | optional | Long-read assembly or hybrid support |
| `platform` | recommended | Determines route and mapper assumptions |
| `database_release` | recommended | Makes QC and taxonomy reproducible |
| `environment` | recommended | Records extraction/library context |

Do not silently fill missing reads from another sample. If a long-read route is unavailable, report it as `NOT_APPLICABLE` or `MISSING_EVIDENCE` instead of creating a pseudo-hybrid result.

## Route selection

| Inputs | Assembly path | Follow-up |
|---|---|---|
| Paired short reads | metaSPAdes-style | map reads, bin, MAG QC, taxonomy |
| Long reads | metaFlye-style | map reads, bin or long-read-aware handoff |
| Short + long reads | hybrid route | compare co-assembly assumptions and preserve both read sets |
| Multiple samples | co-assembly or per-sample design must be declared | differential coverage and batch effects become central |
| Viral-enriched data | viral-aware route | Do not force bacterial MAG criteria onto viral contigs |

The route is a design decision, not a claim of superiority. Record whether assembly is co-assembled, per-sample, or jointly binned.

## Evidence chain

| Stage | Required artifact | Core question |
|---|---|---|
| Reads | normalized sample sheet and read QC | Are inputs suitable and comparable? |
| Assembly | contigs, graph/parameters, version | What sequence space was reconstructed? |
| Coverage | mapping summary and contig depth | Which samples support each contig/bin? |
| Binning | bin FASTA and contig membership | Which contigs form candidate genomes? |
| Completeness | CheckM2/BUSCO-style result and database | How much expected genome signal is recovered? |
| Contamination | marker duplication, strain heterogeneity | Is the bin mixed or redundant? |
| Taxonomy | GTDB-Tk-style lineage and confidence | How is the bin placed, and how ambiguous is it? |
| Dereplication | ANI/representative selection, if used | Is the catalog redundant? |

The report must retain source assembly, source contigs, mapping read set, database release, and process version for every bin.

## MAG quality interpretation

Completeness and contamination must be interpreted together. A bin with high completeness but high contamination is not automatically a high-quality MAG. Marker sets, strain heterogeneity, uneven coverage, chimeric contigs, and database lineage can all affect interpretation.

Taxonomy is evidence, not identity proof. Report unresolved, conflicting, or low-confidence placements. Do not use taxonomy to overwrite a quality failure. A bin can be taxonomically interesting while remaining unsuitable for a particular downstream claim.

## Release states

| Status | Meaning |
|---|---|
| `DRAFT_MAG` | Candidate bin exists but one or more quality/evidence gates are incomplete |
| `QUALITY_REVIEW` | Completeness/contamination evidence is available and requires interpretation |
| `TAXONOMY_REVIEW` | Taxonomic placement is available but ambiguous or conflicting |
| `RELEASE_CANDIDATE` | Declared quality, taxonomy, coverage, and provenance thresholds pass |
| `MISSING_EVIDENCE` | A required metric or database result is unavailable |
| `STUB` | Workflow wiring only; no biological conclusion |

Thresholds should be project-declared. Do not embed a universal quality cutoff without stating the intended use case and marker/database context.

## Coverage and binning safeguards

Coverage is sample- and contig-specific. A single global depth value is insufficient for binning. Preserve mapping method, reference contigs, identity/length filters, breadth/depth summaries, and whether reads were independently validated.

For multi-sample designs, differential coverage can separate genomes that share composition. Batch, extraction, and library effects should be recorded, and the workflow should make it impossible to confuse a co-assembly contig with a sample-specific observation.

## Failure modes

### Completeness is treated as quality

**Trigger:** A bin with high completeness is released without contamination review.

**Mechanism:** Marker duplication or chimerism can make the bin biologically mixed.

**Fix:** Require contamination, strain heterogeneity, and coverage evidence alongside completeness.

### Taxonomy is treated as ground truth

**Trigger:** A low-confidence GTDB-Tk placement overrides assembly/QC evidence.

**Mechanism:** Closely related or novel genomes can produce ambiguous placements.

**Fix:** Preserve confidence, reference release, alternate placements, and unresolved status.

### Co-assembly and binning provenance is lost

**Trigger:** A bin is renamed without source contig IDs or assembly parameters.

**Mechanism:** Downstream users cannot reproduce or audit the MAG.

**Fix:** Emit a membership table, source assembly identity, read mapping context, and checksums.

### Missing databases become zero

**Trigger:** CheckM2 or taxonomy is unavailable and a numeric placeholder is inserted.

**Mechanism:** Missing evidence is silently converted into a false ranking.

**Fix:** Use `MISSING_EVIDENCE`, record the reason, and block release claims.

### Viral or plasmid contigs are forced into bacterial criteria

**Trigger:** One MAG-quality rubric is used for all contigs.

**Mechanism:** Biological unit and marker assumptions differ by element type.

**Fix:** Route viral, plasmid, and bacterial/eukaryotic contigs separately.

## Common errors

| Symptom | Cause | Fix |
|---|---|---|
| Hybrid branch is empty | Long-read path is absent or invalid | Validate optional inputs and label route status |
| Bin depth table is unreproducible | Mapper/filter settings were not archived | Store mapping parameters and contig checksums |
| High contamination despite good completeness | Closely related strains co-binned | Inspect marker duplication and differential coverage |
| Taxonomy changes after database update | Release identity was not pinned | Archive the database release and rerun intentionally |
| Report ranks bins without evidence | Missing values were coerced to zero | Preserve explicit evidence states |

## References

- Chen LX, et al. 2023. CheckM2: a rapid, scalable, and accurate tool for assessing microbial genome quality using machine learning. *Nature Methods* 20:1203–1212 [1].
- Parks DH, et al. 2022. GTDB: an ongoing census of bacterial and archaeal diversity through a phylogenetically consistent, rank normalized taxonomy. *Nucleic Acids Research* 50:D785–D794 [2].
- Nayfach S, et al. 2021. A genomic catalog of Earth's microbiomes. *Nature Biotechnology* 39:499–509 [3].

[1]: https://doi.org/10.1038/s41592-023-01940-w "CheckM2"
[2]: https://doi.org/10.1093/nar/gkab776 "GTDB"
[3]: https://doi.org/10.1038/s41587-020-0718-6 "Microbial genome catalog"

## Related Skills

read-qc
assembly-qc
genome-profiling
