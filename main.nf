nextflow.enable.dsl = 2

include { FASTP_TRIM           } from './modules/local/fastp_trim'
include { BWA_ALIGN_MARKDUP    } from './modules/local/bwa_align_markdup'
include { MOSDEPTH_COVERAGE    } from './modules/local/mosdepth_coverage'
include { BCFTOOLS_CALL_NORM   } from './modules/local/bcftools_call_norm'
include { HAPPY_GIAB_BENCHMARK } from './modules/local/happy_giab_benchmark'

workflow {
    if (!params.samplesheet) {
        error "Missing --samplesheet parameter."
    }

    samples_ch = Channel
        .fromPath(params.samplesheet, checkIfExists: true)
        .splitCsv(header: true)
        .map { row ->
            def meta = [id: row.sample_id, assay: row.assay]
            def r1 = row.fastq_1.startsWith('/') ? file(row.fastq_1, checkIfExists: true) : file("${projectDir}/${row.fastq_1}", checkIfExists: true)
            def r2 = row.fastq_2.startsWith('/') ? file(row.fastq_2, checkIfExists: true) : file("${projectDir}/${row.fastq_2}", checkIfExists: true)
            tuple(meta, [r1, r2])
        }

    fasta_ch      = Channel.value(file(params.fasta, checkIfExists: true))
    fasta_fai_ch  = Channel.value(file("${params.fasta}.fai", checkIfExists: true))
    bwa_idx_ch    = Channel.value(files("${params.fasta}.{amb,ann,bwt,pac,sa}"))
    target_bed_ch = Channel.value(file(params.target_bed, checkIfExists: true))
    truth_vcf_ch  = Channel.value(file(params.truth_vcf, checkIfExists: true))
    truth_tbi_ch  = Channel.value(file("${params.truth_vcf}.tbi", checkIfExists: true))
    truth_bed_ch  = Channel.value(file(params.truth_bed, checkIfExists: true))

    FASTP_TRIM(samples_ch)
    BWA_ALIGN_MARKDUP(FASTP_TRIM.out.trimmed_reads, fasta_ch, bwa_idx_ch)
    MOSDEPTH_COVERAGE(BWA_ALIGN_MARKDUP.out.bam, target_bed_ch)
    BCFTOOLS_CALL_NORM(BWA_ALIGN_MARKDUP.out.bam, fasta_ch, fasta_fai_ch, target_bed_ch)
    HAPPY_GIAB_BENCHMARK(
        BCFTOOLS_CALL_NORM.out.vcf,
        fasta_ch,
        fasta_fai_ch,
        truth_vcf_ch,
        truth_tbi_ch,
        truth_bed_ch
    )
}
