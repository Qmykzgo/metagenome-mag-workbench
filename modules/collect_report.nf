process COLLECT_REPORT {
    tag 'mag-report'
    label 'mag_qc'
    publishDir "${params.outdir}/06_reports", mode: 'copy', overwrite: true

    input:
    path metrics

    output:
    path 'mag_summary.tsv', emit: tsv
    path 'mag_summary.md', emit: markdown

    script:
    """
    python3 ${projectDir}/scripts/summarize_mag.py ${metrics} \\
      --output mag_summary.tsv --markdown mag_summary.md
    """

    stub:
    """
    python3 ${projectDir}/scripts/summarize_mag.py ${metrics} \\
      --output mag_summary.tsv --markdown mag_summary.md
    """
}
