process BCFTOOLS_CALL_NORM {
    tag "${meta.id}"
    publishDir "${params.outdir}/variants", mode: 'copy'

    input:
    tuple val(meta), path(bam), path(bai)
    path fasta
    path fai
    path target_bed

    output:
    tuple val(meta), path("${meta.id}.norm.vcf.gz"), path("${meta.id}.norm.vcf.gz.tbi"), emit: vcf
    path "${meta.id}.target.vcf.gz", emit: target_vcf
    path "${meta.id}.vcf.stats", emit: stats

    script:
    def region_arg = params.region ? "-r ${params.region}" : ""
    """
    bcftools mpileup ${region_arg} -a FORMAT/DP,FORMAT/AD -Ou -f ${fasta} ${bam} \
        | bcftools call -mv -Ou \
        | bcftools filter -s LowQual -e 'QUAL<20 || FORMAT/DP<10' -Ou \
        | bcftools norm -f ${fasta} -m -any -Oz -o ${meta.id}.norm.vcf.gz
    tabix -p vcf ${meta.id}.norm.vcf.gz
    bcftools view -R ${target_bed} -Oz -o ${meta.id}.target.vcf.gz ${meta.id}.norm.vcf.gz
    tabix -p vcf ${meta.id}.target.vcf.gz
    bcftools stats ${meta.id}.norm.vcf.gz > ${meta.id}.vcf.stats
    """
}
