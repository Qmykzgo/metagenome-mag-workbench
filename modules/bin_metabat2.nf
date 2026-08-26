process BIN_METABAT2 {
    tag "${meta.id}:${assembler}:metabat2"
    label 'mag_binning'
    publishDir "${params.outdir}/03_bins", mode: 'copy', overwrite: true

    input:
    tuple val(meta), val(assembler), path(contigs), path(depth)

    output:
    tuple val(meta), val(assembler), val('bin.001'), path("${meta.id}.${assembler}.bin.001.fa"), path("${meta.id}.${assembler}.binning.metrics.tsv"), emit: result

    script:
    """
    metabat2 -i ${contigs} -a ${depth} -o ${meta.id}.${assembler}.bin -m 1500 -t ${task.cpus}
    test -s ${meta.id}.${assembler}.bin.1.fa
    cp ${meta.id}.${assembler}.bin.1.fa ${meta.id}.${assembler}.bin.001.fa
    printf 'sample\\tassembler\\tbin_id\\tstatus\\tcontig_membership\\tnote\\n' > ${meta.id}.${assembler}.binning.metrics.tsv
    printf '${meta.id}\\t${assembler}\\tbin.001\\tAVAILABLE\\tlinked_to_depth_table\\tMetaBAT2-style coverage-aware binning\\n' >> ${meta.id}.${assembler}.binning.metrics.tsv
    """

    stub:
    """
    printf '>stub_${meta.id}_${assembler}_bin_001_contig\\nACGTACGTACGTACGT\\n' > ${meta.id}.${assembler}.bin.001.fa
    printf 'sample\\tassembler\\tbin_id\\tstatus\\tcontig_membership\\tnote\\n' > ${meta.id}.${assembler}.binning.metrics.tsv
    printf '${meta.id}\\t${assembler}\\tbin.001\\tSTUB\\t1\\tno biological binning was performed\\n' >> ${meta.id}.${assembler}.binning.metrics.tsv
    """
}
