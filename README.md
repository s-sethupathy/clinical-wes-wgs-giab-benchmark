# Clinical WES/WGS Secondary Pipeline — Public GIAB HG002 Benchmark (`Nextflow DSL2` + `hap.py`)

A self-contained, reproducible **Nextflow DSL2** germline secondary analysis benchmark built strictly on public **Genome in a Bottle (GIAB) HG002 / NA24385** data (`GRCh38` `chr22:20000000-20300000`) and evaluated against GIAB high-confidence truth sets using Illumina **`hap.py`**.

> **Scope & Confidentiality:** Proprietary clinical laboratory pipelines and client datasets remain confidential under NDA. This repository is a clean public implementation demonstrating pipeline architecture, container-ready Nextflow modularization, resource profiling, and `hap.py` benchmarking using open reference data.

---

## Workflow DAG

```mermaid
flowchart LR
    IN["Samplesheet CSV + Paired-End FASTQ"] --> FASTP["FASTP_TRIM\n(Trimming, Q30 & Yield QC)"]
    FASTP --> BWA["BWA_ALIGN_MARKDUP\n(BWA-MEM + Sort + MarkDup + Stats)"]
    BWA --> MOS["MOSDEPTH_COVERAGE\n(Exon & Target BED Depth >=10x/20x/30x/50x)"]
    BWA --> BCF["BCFTOOLS_CALL_NORM\n(Call, Filter QUAL>=20/DP>=10, Norm)"]
    BCF --> HAP["HAPPY_GIAB_BENCHMARK\n(Illumina hap.py vs GIAB Truth VCF/BED)"]
```

The native Nextflow DAG generated during execution is saved at [`results/pipeline_info/pipeline_dag.mmd`](results/pipeline_info/pipeline_dag.mmd).

---

## GIAB HG002 Validation Results (`hap.py`)

Evaluated on **HG002** (`chr22:20000000-20300000`, `PASS` filter, GIAB high-confidence truth BED) — see [`results/benchmark/HG002.happy.summary.csv`](results/benchmark/HG002.happy.summary.csv):

| Variant Type | Filter | Truth Total | TP | FN | FP | Recall | Precision | F1-Score | Truth Ti/Tv | Query Ti/Tv |
| :--- | :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **SNP** | `PASS` | 556 | 555 | 1 | 2 | **99.82%** | **99.64%** | **99.73%** | 2.48 | 2.35 |
| **INDEL** | `PASS` | 58 | 56 | 2 | 1 | **96.55%** | **98.25%** | **97.39%** | — | — |

### Sequencing & Target Exon Coverage QC
* **Reads:** `111,998` raw paired-end reads (`148 + 148` cycles) → **`106,846` trimmed reads** (`95.40%` retained)
* **Base Quality (Q30):** `86.58%` pre-trimming → **`88.87%` post-trimming** (`+2.29%`; `15.80 Mb` clean yield)
* **Target Exon Mean Depth (`mosdepth`):** **`51.61x`** across `45,201 bp` (`data/HG002_targets_exons.bed`)

---

## Runtime & Resource Utilization (`execution_trace.tsv`)

Measured end-to-end on a **2-CPU local Linux workstation** (`nextflow 26.10.8`, total wall duration **`1m 57s`**, `0.1 CPU hours`, 5/5 tasks succeeded) — full trace in [`results/pipeline_info/execution_trace.tsv`](results/pipeline_info/execution_trace.tsv):

| Process | Status | Wall Time | %CPU | Peak RSS | Peak VMem | Read / Write |
| :--- | :--- | ---: | ---: | ---: | ---: | :--- |
| `FASTP_TRIM (HG002)` | `COMPLETED` | 48.0s | 97.2% | 65.1 MB | 237.5 MB | 38.6 MB / 13.2 MB |
| `BWA_ALIGN_MARKDUP (HG002)` | `COMPLETED` | 28.1s | 126.5% | 172.3 MB | 470.6 MB | 188.7 MB / 80.9 MB |
| `MOSDEPTH_COVERAGE (HG002)` | `COMPLETED` | 2.7s | 61.5% | 200.7 MB | 209.9 MB | 10.6 MB / 879.8 KB |
| `BCFTOOLS_CALL_NORM (HG002)` | `COMPLETED` | 10.3s | 78.9% | 116.1 MB | 1.3 GB | 104.7 MB / 44.3 MB |
| `HAPPY_GIAB_BENCHMARK (HG002)` | `COMPLETED` | 15.0s | 43.8% | 208.5 MB | 1.1 GB | 16.2 MB / 2.0 MB |

---

## Repository Structure

```text
.
├── main.nf                              # Nextflow DSL2 entrypoint
├── nextflow.config                      # Executor, resources, trace/timeline/report/DAG config
├── assets/
│   └── samplesheet_hg002.csv            # Sample manifest
├── modules/local/
│   ├── fastp_trim.nf                    # Read QC & adapter trimming
│   ├── bwa_align_markdup.nf             # BWA-MEM alignment, fixmate, sort, markdup, stats
│   ├── mosdepth_coverage.nf             # Target exon depth & threshold profiling
│   ├── bcftools_call_norm.nf            # Variant calling, filtering & left-normalization
│   └── happy_giab_benchmark.nf          # Official hap.py GIAB benchmarking
├── scripts/
│   └── prepare_chr22_ref.sh             # Downloads GRCh38 chr22 FASTA and builds BWA/FAI indices
├── data/
│   ├── HG002_chr22_R1.fastq.gz          # Public GIAB HG002 chr22 subset R1
│   ├── HG002_chr22_R2.fastq.gz          # Public GIAB HG002 chr22 subset R2
│   ├── HG002_targets_exons.bed          # Target exon BED intervals
│   ├── HG002_truth_chr22.vcf.gz         # GIAB HG002 truth VCF (+ .tbi)
│   └── HG002_truth_chr22.bed            # GIAB high-confidence regions BED
└── results/
    ├── benchmark/HG002.happy.*          # hap.py summary, extended CSV & JSON metrics
    ├── pipeline_info/                   # Nextflow trace TSV, Mermaid DAG, report & timeline HTML
    ├── qc/                              # fastp QC & mosdepth coverage summaries
    └── variants/                        # Normalized VCF stats
```

---

## Reproducing Locally

1. **Fetch & index GRCh38 `chr22.fa`** (one-time ~12 MB compressed download):
   ```bash
   bash scripts/prepare_chr22_ref.sh
   ```
2. **Run the full Nextflow pipeline + `hap.py` validation**:
   ```bash
   nextflow run main.nf -with-dag results/pipeline_info/pipeline_dag.mmd
   ```
3. **Inspect `hap.py` summary & execution trace**:
   ```bash
   cat results/benchmark/HG002.happy.summary.csv
   cat results/pipeline_info/execution_trace.tsv
   ```
