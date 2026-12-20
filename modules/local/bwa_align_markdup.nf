process BWA_ALIGN_MARKDUP {
    tag "${meta.id}"
    publishDir "${params.outdir}/alignment", mode: 'copy', pattern: "*.{bam,bai,stats}"

    input:
    tuple val(meta), path(reads)
    path fasta
    path bwa_idx

    output:
    tuple val(meta), path("${meta.id}.dedup.bam"), path("${meta.id}.dedup.bam.bai"), emit: bam
    path "${meta.id}.samtools.stats", emit: stats

    script:
    """
    bwa mem -t ${task.cpus} -R "@RG\\tID:${meta.id}\\tSM:${meta.id}\\tPL:ILLUMINA" ${fasta} ${reads[0]} ${reads[1]} \
        | samtools fixmate -@ ${task.cpus} -m - - \
        | samtools sort -@ ${task.cpus} -T tmp_sort -o ${meta.id}.sorted.bam -
    samtools markdup -@ ${task.cpus} ${meta.id}.sorted.bam ${meta.id}.dedup.bam
    samtools index -@ ${task.cpus} ${meta.id}.dedup.bam
    samtools stats ${meta.id}.dedup.bam > ${meta.id}.samtools.stats
    rm -f ${meta.id}.sorted.bam
    """
}
