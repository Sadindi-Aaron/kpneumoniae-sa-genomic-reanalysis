#!/bin/bash
# Genome Assembly
# Tool: SPAdes

mkdir -p ~/kpneumoniae/assembly

for SRR in ERR3569676 ERR3569677 ERR3569679 SRR21901333 SRR21901335; do
    spades.py -1 ~/kpneumoniae/fastp_trimmed/${SRR}_1.fastq \
              -2 ~/kpneumoniae/fastp_trimmed/${SRR}_2.fastq \
              -o ~/kpneumoniae/assembly/${SRR} \
              --threads 4
    echo "Done: $SRR"
done
