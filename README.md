# metagenome-mag-workbench

A reproducible, agent-compatible workbench for **metagenome assembly, binning handoff, MAG quality assessment, and taxonomy evidence**.

> A co-assembly is not a MAG, and a complete-looking bin is not automatically uncontaminated or taxonomically resolved. This workbench keeps assembly, coverage, binning, completeness, contamination, taxonomy, and provenance as separate evidence layers.

## What this repository does

The first release provides a transparent workflow contract for short-read and long-read metagenome routes. It emits a co-assembly artifact, coverage/depth handoff, binning handoff, MAG quality evidence, taxonomy evidence, and an aggregate report. The test profile uses tiny synthetic fixtures and stub mode to validate wiring only.

| Layer | Initial behavior |
|---|---|
| Input gate | Validates sample identity, read paths, platform, and optional reference/database metadata |
| Assembly | Runs a metaSPAdes-style or metaFlye-style route based on declared reads |
| Coverage | Records contig/bin depth handoff and mapping provenance |
| Binning | Emits MetaBAT2-style bin handoff with source-assembly identity |
| MAG QC | Captures CheckM2-style completeness/contamination states |
| Taxonomy | Captures GTDB-Tk-style taxonomy and ambiguity states |
| Report | Emits TSV and Markdown with evidence gaps and release status |

## Quick start

```bash
python3 scripts/validate_repo.py
python3 scripts/validate_samplesheet.py assets/test-data/samplesheet.csv --check-paths
nextflow run main.nf -profile test -stub-run --outdir results/test
```

A real run requires site-approved assemblers, mapping tools, binning tools, and reference databases:

```bash
python3 scripts/validate_samplesheet.py path/to/samplesheet.csv --check-paths
nextflow run main.nf \
  -profile docker \
  --input path/to/samplesheet.csv \
  --outdir results/my_metagenome \
  -resume
```

## Sample-sheet contract

Each row represents one metagenome sample. `sample` and `reads1` are required. `reads2` is required for paired short-read routes. `long_reads` is optional and enables long-read or hybrid evidence. `platform`, `genome_size`, `database_release`, and `environment` are carried into provenance.

```csv
sample,reads1,reads2,long_reads,platform,genome_size,database_release,environment
community_fixture,assets/test-data/short_R1.fastq,assets/test-data/short_R2.fastq,,illumina,unknown,declared_only,synthetic_test
```

For real projects, preserve extraction batch, library preparation, read preprocessing, database release, and sample-level provenance. Do not compare bins assembled from different biological inputs without labeling the design.

## Evidence gates

| Gate | Evidence | What it supports |
|---|---|---|
| Assembly | contig FASTA, assembler version, parameters, co-assembly identity | Reproducible contig set |
| Coverage | mapping method, depth table, read set, mapping rate | Coverage-aware binning |
| Binning | bin FASTA, source contigs, binning tool/version | Candidate MAG handoff |
| Completeness | CheckM2/BUSCO-style estimate and database release | Recovered genome fraction |
| Contamination | marker duplication and strain-heterogeneity evidence | Purity warning or release decision |
| Taxonomy | GTDB-Tk-style lineage, database release, confidence/ambiguity | Taxonomic placement, not absolute identity |
| Dereplication | ANI/representative selection, if used | Non-redundant catalog construction |
| Release | all provenance and caveats | Draft MAG, high-quality MAG candidate, or incomplete evidence |

A MAG release status should consider completeness and contamination together, plus taxonomy ambiguity, strain heterogeneity, coverage, and provenance. Missing evidence is labeled `MISSING_EVIDENCE`, not converted to zero.

## Output layout

```text
results/<project>/
├── 01_assembly/
├── 02_coverage/
├── 03_bins/
├── 04_mag_qc/
├── 05_taxonomy/
├── 06_reports/
│   ├── mag_summary.tsv
│   └── mag_summary.md
└── provenance/
```

## Limitations and safety

The fixture is synthetic and makes no biological claim. A stub-run result cannot support a MAG quality or taxonomy conclusion. Large public metagenomes, patient data, private databases, and third-party binaries are not bundled. Database and taxonomy conclusions depend on release identity and must be archived with the result.

## Roadmap

Planned extensions include metaSPAdes versus metaFlye shootouts, differential coverage across samples, strain-resolved binning, CheckM2/GUNC, GTDB-Tk integration, dereplication, viral contig routes, and benchmark datasets with independent validation.

## References

[1]: https://github.com/GPTomics/bioSkills "GPTomics bioSkills"
[2]: https://github.com/Qmykzgo/denovo-assembly-kit "Qmykzgo denovo-assembly-kit"
[3]: https://github.com/Qmykzgo/assembly-shootout "Qmykzgo assembly-shootout"
[4]: https://doi.org/10.1038/nbt.3893 "Metagenome binning and MAG quality"
