## Overview

This skill plans metagenome assembly-to-MAG workflows and interprets completeness, contamination, coverage, taxonomy, and provenance together. It avoids treating a co-assembly or a high completeness value as a finished biological result.

## Prerequisites

- Validated short-read and/or long-read sample sheet.
- Declared co-assembly or per-sample design.
- Approved assemblers, mappers, binning tools, and QC/taxonomy databases for real execution.
- Database release and sample/library provenance.

## Quick Start

- "Design a metagenome workflow for paired short reads with MAG QC and taxonomy."
- "Run the MAG workbench in stub mode and verify the evidence chain."
- "Explain what coverage and contamination evidence is missing for this bin."
- "Compare co-assembly with per-sample assembly without changing the biological inputs."

## Example Prompts

> "This bin is 96% complete but 18% contaminated. What release language is defensible?"

> "The taxonomy database was updated between runs. Which provenance fields must be recorded?"

> "Add long-read support without silently converting a short-read sample into a hybrid result."

## What the Agent Will Do

The agent will validate sample and library metadata, choose an explicit assembly route, preserve contig and bin provenance, carry coverage into binning, keep completeness and contamination separate, report taxonomy confidence and database release, and assign a conservative MAG status.

## Tips

Do not use patient data or private databases in public fixtures. Keep source contig IDs and mapping provenance. Treat viral and plasmid elements as separate biological routes when their marker/QC assumptions differ. A `STUB` result is workflow wiring only.

## Related Skills

read-qc
assembly-qc
genome-profiling
