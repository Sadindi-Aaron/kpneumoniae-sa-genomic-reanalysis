#!/bin/bash
# Assembly Quality Assessment
# Tool: QUAST

mkdir -p ~/kpneumoniae/quast_results

quast.py ~/kpneumoniae/assembly/ERR3569676/contigs.fasta \
         ~/kpneumoniae/assembly/ERR3569677/contigs.fasta \
         ~/kpneumoniae/assembly/ERR3569679/contigs.fasta \
         ~/kpneumoniae/assembly/SRR21901333/contigs.fasta \
         ~/kpneumoniae/assembly/SRR21901335/contigs.fasta \
         -o ~/kpneumoniae/quast_results \
         --threads 4
