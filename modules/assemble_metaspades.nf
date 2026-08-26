process ASSEMBLE_METASPADES {
    tag "${meta.id}:metaspades"
    label 'mag_assembly'

    input:
    tuple val(meta), path(reads1), path(reads2)

    output:
    tuple val(meta), val('metaspades'), path("${meta.id}.metaspades.contigs.fa"), path("${meta.id}.reads1.fastq"), path("${meta.id}.reads2.fastq"), path("${meta.id}.metaspades.metrics.tsv"), emit: result

    script:
    """
    metaspades.py -1 ${reads1} -2 ${reads2} -o metaspades_out -t ${task.cpus} -m 2
    test -s metaspades_out/contigs.fasta
    cp metaspades_out/contigs.fasta ${meta.id}.metaspades.contigs.fa
    cp ${reads1} ${meta.id}.reads1.fastq
    cp ${reads2} ${meta.id}.reads2.fastq
    printf 'sample\\tassembler\\tstatus\\tcontig_count\\ttotal_length_bp\\tnote\\n' > ${meta.id}.metaspades.metrics.tsv
    printf '${meta.id}\\tmetaspades\\tAVAILABLE\\tNA\\tNA\\tmetaSPAdes-style co-assembly; inspect contigs and coverage\\n' >> ${meta.id}.metaspades.metrics.tsv
    """

    stub:
    """
    printf '>stub_${meta.id}_metaspades_contig\\nACGTACGTACGTACGTACGTACGT\\n' > ${meta.id}.metaspades.contigs.fa
    cp ${reads1} ${meta.id}.reads1.fastq
    cp ${reads2} ${meta.id}.reads2.fastq
    printf 'sample\\tassembler\\tstatus\\tcontig_count\\ttotal_length_bp\\tnote\\n' > ${meta.id}.metaspades.metrics.tsv
    printf '${meta.id}\\tmetaspades\\tSTUB\\t1\\t24\\tno biological assembly was performed\\n' >> ${meta.id}.metaspades.metrics.tsv
    """
}
