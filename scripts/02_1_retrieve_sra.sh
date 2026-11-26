#!/usr/bin/env bash
# Retrieve raw paired-end Illumina datasets from NCBI SRA
set -Eeuo pipefail

ACCESSION_FILE="${1:-data/sra_accessions.txt}"
OUT_DIR="${2:-data/raw_reads}"
THREADS="${THREADS:-4}"

mkdir -p "$OUT_DIR"

while IFS= read -r ACC || [[ -n "$ACC" ]]; do
    [[ -z "$ACC" || "$ACC" =~ ^# ]] && continue
    echo "Fetching $ACC..."
    prefetch "$ACC" --output-directory "$OUT_DIR"
    fasterq-dump "$OUT_DIR/$ACC/$ACC.sra" --split-files --threads "$THREADS" --outdir "$OUT_DIR"
    gzip -f "$OUT_DIR/${ACC}_1.fastq" "$OUT_DIR/${ACC}_2.fastq"
    rm -rf "$OUT_DIR/$ACC"
done < "$ACCESSION_FILE"
