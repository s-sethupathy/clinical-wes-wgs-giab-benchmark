process MOSDEPTH_COVERAGE {
    tag "${meta.id}"
    publishDir "${params.outdir}/qc/coverage", mode: 'copy'

    input:
    tuple val(meta), path(bam), path(bai)
    path target_bed

    output:
    path "${meta.id}.mosdepth.summary.txt", emit: summary
    path "${meta.id}.regions.bed.gz", emit: regions
    path "${meta.id}.thresholds.bed.gz", emit: thresholds

    script:
    """
    mosdepth --threads ${task.cpus} --by ${target_bed} --thresholds 10,20,30,50 ${meta.id} ${bam}
    """
}
