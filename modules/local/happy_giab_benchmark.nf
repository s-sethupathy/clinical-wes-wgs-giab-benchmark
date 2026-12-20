process HAPPY_GIAB_BENCHMARK {
    tag "${meta.id}"
    publishDir "${params.outdir}/benchmark", mode: 'copy'

    input:
    tuple val(meta), path(query_vcf), path(query_tbi)
    path fasta
    path fai
    path truth_vcf
    path truth_tbi
    path truth_bed

    output:
    path "${meta.id}.happy.summary.csv", emit: summary_csv
    path "${meta.id}.happy.extended.csv", emit: extended_csv
    path "${meta.id}.happy.metrics.json.gz", emit: metrics_json

    script:
    """
    HGREF=${fasta} ${params.happy_bin} \
        ${truth_vcf} \
        ${query_vcf} \
        -f ${truth_bed} \
        -r ${fasta} \
        -l ${params.region} \
        --pass-only \
        --threads ${task.cpus} \
        -o ${meta.id}.happy
    """
}
