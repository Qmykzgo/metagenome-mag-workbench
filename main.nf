nextflow.enable.dsl=2

include { ASSEMBLE_METASPADES } from './modules/assemble_metaspades'
include { ASSEMBLE_METAFLYE } from './modules/assemble_metaflye'
include { MAP_COVERAGE as MAP_COVERAGE_SHORT } from './modules/map_coverage'
include { MAP_LONG_COVERAGE } from './modules/map_long_coverage'
include { BIN_METABAT2 as BIN_METABAT2_SHORT } from './modules/bin_metabat2'
include { BIN_METABAT2 as BIN_METABAT2_LONG } from './modules/bin_metabat2'
include { QC_MAG as QC_MAG_SHORT } from './modules/qc_mag'
include { QC_MAG as QC_MAG_LONG } from './modules/qc_mag'
include { COLLECT_REPORT } from './modules/collect_report'
include { PROVENANCE } from './modules/provenance'

workflow {
    samplesheet = Channel.fromPath(params.input, checkIfExists: true)
    rows = samplesheet.splitCsv(header: true)

    inputs = rows.map { row ->
        def meta = [
            id: row.sample.toString().trim(),
            platform: (row.platform ?: '').toString().trim(),
            database_release: (row.database_release ?: '').toString().trim(),
            environment: (row.environment ?: '').toString().trim()
        ]
        tuple(meta, file(row.reads1), file(row.reads2 ?: 'assets/test-data/empty.fastq'), file(row.long_reads ?: 'assets/test-data/empty.fastq'))
    }

    short_assembly = inputs.map { meta, reads1, reads2, long_reads -> tuple(meta, reads1, reads2) }
    long_assembly = inputs.map { meta, reads1, reads2, long_reads -> tuple(meta, long_reads) }

    short_result = ASSEMBLE_METASPADES(short_assembly)
    long_result = ASSEMBLE_METAFLYE(long_assembly)

    short_coverage_input = short_result.result
        .map { meta, assembler, contigs, reads1, reads2, assembly_metrics -> tuple(meta, assembler, contigs, reads1, reads2) }
    long_coverage_input = long_result.result
        .map { meta, assembler, contigs, long_reads, assembly_metrics -> tuple(meta, assembler, contigs, long_reads) }

    short_coverage = MAP_COVERAGE_SHORT(short_coverage_input)
    long_coverage = MAP_LONG_COVERAGE(long_coverage_input)

    short_bin_input = short_result.result
        .combine(short_coverage.result, by: 0)
        .map { joined -> tuple(joined[0], joined[1], joined[2], joined[7]) }
    long_bin_input = long_result.result
        .combine(long_coverage.result, by: 0)
        .map { joined -> tuple(joined[0], joined[1], joined[2], joined[6]) }

    short_bins = BIN_METABAT2_SHORT(short_bin_input)
    long_bins = BIN_METABAT2_LONG(long_bin_input)

    short_qc_input = short_bins.result
        .map { meta, assembler, bin_id, bin_fasta, binning_metrics -> tuple(meta, assembler, bin_id, bin_fasta, binning_metrics) }
    long_qc_input = long_bins.result
        .map { meta, assembler, bin_id, bin_fasta, binning_metrics -> tuple(meta, assembler, bin_id, bin_fasta, binning_metrics) }

    short_qc = QC_MAG_SHORT(short_qc_input)
    long_qc = QC_MAG_LONG(long_qc_input)

    mag_metrics = short_qc.result.mix(long_qc.result).collect()
    COLLECT_REPORT(mag_metrics)
    PROVENANCE(samplesheet)
}
