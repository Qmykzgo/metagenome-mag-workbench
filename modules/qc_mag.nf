process QC_MAG {
    tag "${meta.id}:${assembler}:mag-qc"
    label 'mag_qc'
    publishDir "${params.outdir}/04_mag_qc", mode: 'copy', overwrite: true

    input:
    tuple val(meta), val(assembler), val(bin_id), path(bin_fasta), path(binning_metrics)

    output:
    path "${meta.id}.${assembler}.${bin_id}.mag.metrics.tsv", emit: result

    script:
    """
    printf 'sample\\tassembler\\tbin_id\\tassembly_status\\tcoverage_status\\tbinning_status\\tcompleteness_pct\\tcontamination_pct\\ttaxonomy_status\\ttaxonomy_lineage\\tstrain_heterogeneity\\trelease_status\\tnote\\n' > ${meta.id}.${assembler}.${bin_id}.mag.metrics.tsv
    printf '${meta.id}\\t${assembler}\\t${bin_id}\\tAVAILABLE\\tAVAILABLE\\tAVAILABLE\\t%s\\t%s\\t%s\\t%s\\t%s\\t%s\\tMAG evidence requires pinned CheckM2/GTDB-Tk databases and independent review\\n' \\
      'MISSING_EVIDENCE' 'MISSING_EVIDENCE' 'MISSING_EVIDENCE' 'UNRESOLVED' 'MISSING_EVIDENCE' 'MISSING_EVIDENCE' >> ${meta.id}.${assembler}.${bin_id}.mag.metrics.tsv
    """

    stub:
    """
    printf 'sample\\tassembler\\tbin_id\\tassembly_status\\tcoverage_status\\tbinning_status\\tcompleteness_pct\\tcontamination_pct\\ttaxonomy_status\\ttaxonomy_lineage\\tstrain_heterogeneity\\trelease_status\\tnote\\n' > ${meta.id}.${assembler}.${bin_id}.mag.metrics.tsv
    printf '${meta.id}\\t${assembler}\\t${bin_id}\\tSTUB\\tSTUB\\tSTUB\\tSTUB\\tSTUB\\tSTUB\\tUNRESOLVED\\tSTUB\\tSTUB\\tno biological MAG QC or taxonomy was performed\\n' >> ${meta.id}.${assembler}.${bin_id}.mag.metrics.tsv
    """
}
