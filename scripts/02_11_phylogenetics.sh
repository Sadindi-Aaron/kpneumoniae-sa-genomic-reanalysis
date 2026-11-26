#!/bin/bash
# Phylogenetic Analysis
# Tools: Snippy v4.6.0, IQ-TREE v2.0.7

mkdir -p ~/kpneumoniae/snippy

conda activate snippy_env

for SRR in ERR3569676 ERR3569677 ERR3569679 SRR21901333 SRR21901335; do
    snippy --cpus 4 \
           --outdir ~/kpneumoniae/snippy/${SRR} \
           --ref ~/kpneumoniae/fastani/GCF_000240185.1_ASM24018v2_genomic.fna \
           --R1 ~/kpneumoniae/fastp_trimmed/${SRR}_1.fastq \
           --R2 ~/kpneumoniae/fastp_trimmed/${SRR}_2.fastq \
           --force
    echo "Done: $SRR"
done
cd ~/kpneumoniae/snippy
snippy-core --ref ~/kpneumoniae/fastani/GCF_000240185.1_ASM24018v2_genomic.fna \
            ERR3569676 ERR3569677 ERR3569679 SRR21901333 SRR21901335

iqtree2 -s ~/kpneumoniae/snippy/core.aln \
        -m GTR+G \
        -bb 1000 \
        -nt AUTO \
        -pre ~/kpneumoniae/snippy/kpneumoniae_tree
