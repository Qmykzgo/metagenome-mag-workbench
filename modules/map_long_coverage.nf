process MAP_LONG_COVERAGE {
    tag "${meta.id}:${assembler}:long-coverage"
    label 'mag_coverage'
    publishDir "${params.outdir}/02_coverage", mode: 'copy', overwrite: true

    input:
    tuple val(meta), val(assembler), path(contigs), path(long_reads)

    output:
    tuple val(meta), val(assembler), path("${meta.id}.${assembler}.depth.tsv"), emit: result

    script:
    """
    minimap2 -ax map-ont ${contigs} ${long_reads} > ${meta.id}.${assembler}.sam
    samtools view -bS ${meta.id}.${assembler}.sam | samtools sort -o ${meta.id}.${assembler}.bam
    samtools index ${meta.id}.${assembler}.bam
    jgi_summarize_bam_contig_depths --outputDepth ${meta.id}.${assembler}.depth.tsv ${meta.id}.${assembler}.bam
    """

    stub:
    """
    printf 'contigName\\t${meta.id}.depth\\n' > ${meta.id}.${assembler}.depth.tsv
    printf 'stub_${meta.id}_contig\\t1.0\\n' >> ${meta.id}.${assembler}.depth.tsv
    """
}
