# Secondary Genomic Reanalysis of Five South African *Klebsiella pneumoniae* Genomes: An Integrated Pilot Analysis of Antimicrobial Resistance, Antigen Loci, Phylogenomics and the Pangenome

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24560098.svg)](https://doi.org/10.5281/zenodo.24560098)

## Overview
This repository hosts the reproducible bioinformatics scripts, Conda environment specifications, sample provenance metadata, and lightweight summary outputs for a five-genome pilot reanalysis of publicly available South African *Klebsiella pneumoniae* Illumina whole-genome sequencing datasets from Tygerberg (`PRJEB34702`) and Tembisa (`PRJNA850834`).

The workflow integrates read quality control, de novo assembly, assembly completeness and species confirmation (QUAST, BUSCO, FastANI), multilocus sequence typing (MLST), antimicrobial resistance (AMR) and virulence profiling, plasmid replicon and mobile genetic element (MGE) screening, capsular (K) and O-antigen locus typing (including read-level evaluation of an unresolved O-locus call in `ERR3569679`), core-SNP phylogenomics, and pangenome gene-content analysis.

---

## Dataset Provenance (NCBI SRA)
Raw paired-end Illumina sequencing reads were retrieved from the NCBI Sequence Read Archive (SRA) and are cross-referenced in `metadata/sample_index.csv`:

| SRA Accession | Collection Site | BioProject | MLST | K / O Locus Assignment |
| :--- | :--- | :--- | :--- | :--- |
| `ERR3569676` | Tygerberg, South Africa | `PRJEB34702` | ST307 | KL102 / O2β |
| `ERR3569677` | Tygerberg, South Africa | `PRJEB34702` | ST307 | KL102 / O2β |
| `ERR3569679` | Tygerberg, South Africa | `PRJEB34702` | ST101 | KL17 / O-locus unresolved |
| `SRR21901333` | Tembisa, South Africa | `PRJNA850834` | ST307 | KL102 / O2β |
| `SRR21901335` | Tembisa, South Africa | `PRJNA850834` | ST307 | KL102 / O2β |

---

## Bioinformatics Tools & Versions
All analyses were executed in an Ubuntu Linux environment using isolated Conda environments (`scripts/envs/`):
* **Read QC & Pre-processing:** FastQC `v0.12.1`, MultiQC `v1.33`, fastp `v0.23.4` (`--qualified_quality_phred 30`)
* **De Novo Assembly & QC:** SPAdes `v3.15.5` (`--careful`), QUAST `v5.3.0`, BUSCO `v5.5.0` (`enterobacterales_odb10`)
* **Species Confirmation:** FastANI `v1.34` (against *K. pneumoniae* HS11286 reference `GCF_000240185.1`)
* **MLST & Virulence Profiling:** Kleborate `v3.2.4` (`-p kpsc`), ABRicate `v1.4.0` (VFDB `2026-04-03`)
* **AMR Profiling:** AMRFinderPlus `v4.2.7` (NCBI AMR DB `2026-03-24.1`), ResFinder `v4.7.2`
* **Plasmids & Mobile Genetic Elements:** MOB-suite `v3.1.9`, ISEScan `v1.7.3`
* **Surface Antigen Typing:** Kaptive `v3.2.1` (`kpsc_k`, `kpsc_o`), Bowtie2, BLAST+
* **Core-SNP Phylogeny:** Snippy `v5.0.0-dev` (study reference: `SRR21901333`), IQ-TREE `v1.6.12`, iTOL `v7.6`
* **Pangenome Analysis:** Prokka `v1.15.6`, Panaroo `v1.3.0` (`--clean-mode strict`)

---

## Repository Structure
```text
├── README.md
├── .gitignore
├── data/
│   └── sra_accessions.txt               # NCBI SRA run accessions (n = 5)
├── metadata/
│   └── sample_index.csv                 # Manuscript ID, SRA, BioSample, and BioProject index
├── scripts/
│   ├── envs/                            # Reproducible Conda environment YAML specifications
│   ├── common.sh                        # Shared logging, validation, and environment helper functions
│   ├── setup_envs.sh                    # Automated Conda environment creation script
│   ├── summarize_kleborate.py           # Helper script extracting summary tables from Kleborate output
│   ├── workflow_commands.txt            # Tabular summary of pipeline scripts, tools, and versions
│   ├── 00_fetch_reference.sh            # Retrieval of reference genome GCF_000240185.1
│   ├── 02_1_retrieve_sra.sh             # NCBI SRA Toolkit retrieval (prefetch & fasterq-dump)
│   ├── 02_2a_read_qc.sh                 # FastQC v0.12.1 and MultiQC v1.33 read quality control
│   ├── 02_2b_trimming.sh                # fastp v0.23.4 adapter trimming and Q30 quality filtering
│   ├── 02_3a_assembly.sh                # SPAdes v3.15.5 (--careful) de novo assembly
│   ├── 02_3b_quast_qc.sh                # QUAST v5.3.0 assembly contiguity and length metrics
│   ├── 02_3c_busco.sh                   # BUSCO v5.5.0 (enterobacterales_odb10) completeness assessment
│   ├── 02_4_fastani.sh                  # FastANI v1.34 species confirmation vs. GCF_000240185.1
│   ├── 02_5_kleborate_mlst.sh           # Kleborate v3.2.4 MLST and KpSC locus screening
│   ├── 02_6_amr.sh                      # AMRFinderPlus v4.2.7 and ResFinder v4.7.2 AMR screening
│   ├── 02_7_virulence_vfdb.sh           # ABRicate v1.4.0 VFDB virulence screening
│   ├── 02_8_mobsuite.sh                 # MOB-suite v3.1.9 plasmid reconstruction and replicon typing
│   ├── 02_9_isescan.sh                  # ISEScan v1.7.3 insertion-sequence screening
│   ├── 02_10_kaptive.sh                 # Kaptive v3.2.1 K- and O-locus typing + read-mapping check
│   ├── 02_11_phylogenetics.sh           # Snippy v5.0.0-dev core-SNP alignment & IQ-TREE v1.6.12
│   └── 02_12_pangenome.sh               # Prokka v1.15.6 annotation and Panaroo v1.3.0 pangenome
├── results/
│   ├── 01_reads_qc/                     # MultiQC HTML report, coverage, GC, and quality plots
│   ├── 02_assemblies_qc/                # QUAST report, Nx plot, BUSCO summary, and FastANI results
│   ├── 03_mlst_virulence/               # Kleborate and ABRicate VFDB summary tables
│   ├── 04_plasmids_amr/                 # Integrated plasmid replicon, ResFinder, and AMR tables
│   ├── 05_pangenome_phylogeny/          # Panaroo gene presence/absence matrix & IQ-TREE treefiles
│   └── 06_serotyping/                   # Kaptive K- and O-locus summary tables
└── supplementary_materials/             # Manuscript Supplementary Tables S1–S9 and Figures S1–S3
```

---

## Reproducing the Workflow
1. **Recreate Conda environments:**
   ```bash
   bash scripts/setup_envs.sh
   ```
2. **Download raw reads from NCBI SRA and the reference genome:**
   ```bash
   bash scripts/02_1_retrieve_sra.sh
   bash scripts/00_fetch_reference.sh
   ```
3. **Execute pipeline stages sequentially** (`02_2a_read_qc.sh` through `02_12_pangenome.sh`).

---

## Zenodo Permanent Archive & DOI
Large intermediate and archival files—including SPAdes draft assemblies (`results/02_assemblies_qc/assemblies/*.fasta`), full core-genome alignments (`*.aln`), Prokka annotations, and full supplementary workbooks—are permanently archived on Zenodo:
* **Zenodo DOI:** https://doi.org/10.5281/zenodo.24560098

---

## Authors & Affiliations
Daniel Sano¹, Davison Anotida Muzondo¹, Aaron Sadindi¹, Blessed Kudakwashe Madana¹, Branham Kwaramba¹, Prosper Ndhlela¹, Convenience Chikwenya¹, Lyn Zihumo¹, Salody Sandra Shumba¹, Cecily Nkomo¹, Elliot Nyagumbo², Gerald Mboowa³, **Fanuel Songwe¹\***

1. Department of Applied Biosciences and Biotechnology, Faculty of Science and Technology, Midlands State University, Gweru, Zimbabwe
2. Department of Research and Innovation, National Pathology Research and Diagnostic Centre, Midlands State University, Gweru, Zimbabwe
3. African Center of Excellence in Bioinformatics and Data-Intensive Sciences, Makerere University, Kampala, Uganda

*Corresponding Author: Dr. Fanuel Songwe (`songwef@staff.msu.ac.zw`)*
