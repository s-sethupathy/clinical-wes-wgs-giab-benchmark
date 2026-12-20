process FASTP_TRIM {
    tag "${meta.id}"
    publishDir "${params.outdir}/qc/trimming", mode: 'copy', pattern: "*.{json,html}"

    input:
    tuple val(meta), path(reads)

    output:
    tuple val(meta), path("${meta.id}_R{1,2}.trim.fq.gz"), emit: trimmed_reads
    path "${meta.id}.fastp.json", emit: json
    path "${meta.id}.fastp.html", emit: html

    script:
    """
    fastp \
        -i ${reads[0]} -I ${reads[1]} \
        -o ${meta.id}_R1.trim.fq.gz \
        -O ${meta.id}_R2.trim.fq.gz \
        --detect_adapter_for_pe \
        --thread ${task.cpus} \
        --json ${meta.id}.fastp.json \
        --html ${meta.id}.fastp.html
    """
}
