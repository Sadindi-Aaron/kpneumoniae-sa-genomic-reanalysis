#!/usr/bin/env bash
# Raw Read Quality Control using FastQC v0.12.1 and MultiQC v1.33
set -Eeuo pipefail

RAW_DIR="${1:-data/raw_reads}"
OUT_DIR="${2:-Results/01_reads_qc}"
THREADS="${THREADS:-4}"

mkdir -p "$OUT_DIR/fastqc"

fastqc "$RAW_DIR"/*.fastq.gz -o "$OUT_DIR/fastqc" --threads "$THREADS"
multiqc "$OUT_DIR/fastqc" -o "$OUT_DIR" -n multiqc_report.html
