#!/usr/bin/env bash
set -euo pipefail

mkdir -p data/ref
cd data/ref

if [ ! -f chr22.fa ]; then
    echo "Downloading UCSC hg38 chr22 FASTA..."
    curl -fsSL -o chr22.fa.gz https://hgdownload.soe.ucsc.edu/goldenPath/hg38/chromosomes/chr22.fa.gz
    gunzip -f chr22.fa.gz
fi

if [ ! -f chr22.fa.fai ]; then
    samtools faidx chr22.fa
fi

if [ ! -f chr22.fa.bwt ]; then
    bwa index chr22.fa
fi

echo "Reference ready in data/ref/chr22.fa"
