process ASSEMBLE_METAFLYE {
    tag "${meta.id}:metaflye"
    label 'mag_assembly'

    input:
    tuple val(meta), path(long_reads)

    output:
    tuple val(meta), val('metaflye'), path("${meta.id}.metaflye.contigs.fa"), path("${meta.id}.long_reads.fastq"), path("${meta.id}.metaflye.metrics.tsv"), emit: result

    script:
    def preset = meta.platform.toLowerCase() == 'pacbio-hifi' ? '--pacbio-hifi' : '--nano-hq'
    """
    metaflye ${preset} ${long_reads} --out-dir metaflye_out --threads ${task.cpus}
    test -s metaflye_out/assembly.fasta
    cp metaflye_out/assembly.fasta ${meta.id}.metaflye.contigs.fa
    cp ${long_reads} ${meta.id}.long_reads.fastq
    printf 'sample\\tassembler\\tstatus\\tcontig_count\\ttotal_length_bp\\tnote\\n' > ${meta.id}.metaflye.metrics.tsv
    printf '${meta.id}\\tmetaflye\\tAVAILABLE\\tNA\\tNA\\tmetaFlye-style long-read co-assembly; inspect long-read depth\\n' >> ${meta.id}.metaflye.metrics.tsv
    """

    stub:
    """
    printf '>stub_${meta.id}_metaflye_contig\\nACGTACGTACGTACGTACGTACGTACGT\\n' > ${meta.id}.metaflye.contigs.fa
    cp ${long_reads} ${meta.id}.long_reads.fastq
    printf 'sample\\tassembler\\tstatus\\tcontig_count\\ttotal_length_bp\\tnote\\n' > ${meta.id}.metaflye.metrics.tsv
    printf '${meta.id}\\tmetaflye\\tSTUB\\t1\\t28\\tno biological assembly was performed\\n' >> ${meta.id}.metaflye.metrics.tsv
    """
}
