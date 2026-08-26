process MAP_COVERAGE {
    tag "${meta.id}:${assembler}:coverage"
    label 'mag_coverage'
    publishDir "${params.outdir}/02_coverage", mode: 'copy', overwrite: true

    input:
    tuple val(meta), val(assembler), path(contigs), path(reads_a), path(reads_b)

    output:
    tuple val(meta), val(assembler), path("${meta.id}.${assembler}.depth.tsv"), emit: result

    script:
    def preset = meta.platform.toLowerCase() == 'ont' ? 'map-ont' : 'sr'
    """
    minimap2 -ax ${preset} ${contigs} ${reads_a} ${reads_b} > ${meta.id}.${assembler}.sam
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
