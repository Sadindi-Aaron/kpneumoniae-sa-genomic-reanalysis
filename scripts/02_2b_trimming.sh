#!/usr/bin/env bash
# Read Trimming and Quality Filtering (Phred >= Q30)
# Tool: fastp v0.23.4
set -Eeuo pipefail

RAW_DIR="${1:-data/raw_reads}"
TRIM_DIR="${2:-data/trimmed_reads}"
REPORT_DIR="${3:-results/01_reads_qc/fastp}"
THREADS="${THREADS:-4}"
ISOLATES=("ERR3569676" "ERR3569677" "ERR3569679" "SRR21901333" "SRR21901335")

mkdir -p "$TRIM_DIR" "$REPORT_DIR"

for SRR in "${ISOLATES[@]}"; do
    # Detect compressed (.fastq.gz) or uncompressed (.fastq) input reads
    if [[ -f "$RAW_DIR/${SRR}_1.fastq.gz" ]]; then
        R1="$RAW_DIR/${SRR}_1.fastq.gz"
        R2="$RAW_DIR/${SRR}_2.fastq.gz"
    else
        R1="$RAW_DIR/${SRR}_1.fastq"
        R2="$RAW_DIR/${SRR}_2.fastq"
    fi

    fastp -i "$R1" \
          -I "$R2" \
          -o "$TRIM_DIR/${SRR}_1.trimmed.fastq.gz" \
          -O "$TRIM_DIR/${SRR}_2.trimmed.fastq.gz" \
          --qualified_quality_phred 30 \
          --thread "$THREADS" \
          -h "$REPORT_DIR/${SRR}_fastp.html" \
          -j "$REPORT_DIR/${SRR}_fastp.json"

    echo "Done: $SRR"
done
