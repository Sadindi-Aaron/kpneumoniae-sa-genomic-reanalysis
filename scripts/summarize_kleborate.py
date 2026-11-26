#!/usr/bin/env python3
"""Summarize Kleborate v3 KpSC output while preserving full unfiltered tables."""
import csv
import pathlib
import sys

if len(sys.argv) != 3:
    sys.exit("Usage: summarize_kleborate.py <klebsiella_pneumo_complex_output.txt> <summary_output.tsv>")

src = pathlib.Path(sys.argv[1])
dst = pathlib.Path(sys.argv[2])
dst_values = dst.with_name(f"{dst.stem}_values{dst.suffix}")

PRIORITY_COLS = [
    "strain", "species", "species_match", "ST",
    "virulence_score", "resistance_score",
    "num_resistance_classes", "num_resistance_genes",
    "Yersiniabactin", "YbST", "Colibactin", "CbST",
    "Aerobactin", "AbST", "Salmochelin", "SmST",
    "RmpADC", "RmST", "rmpA2",
    "K_locus", "K_type", "K_locus_confidence",
    "O_locus", "O_type", "O_locus_confidence",
    "Bla_carb_acquired", "Bla_ESBL_acquired", "Bla_acquired",
    "Omp_mutations", "Col_mutations", "Flq_mutations",
]

with src.open(newline="") as f:
    reader = csv.DictReader(f, delimiter="\t")
    if not reader.fieldnames:
        raise ValueError(f"Empty Kleborate report: {src}")
    rows = list(reader)

# 1. Keep priority columns that exist in this Kleborate output
selected = [c for c in PRIORITY_COLS if c in reader.fieldnames]
with dst.open("w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=selected, delimiter="\t", extrasaction="ignore")
    w.writeheader()
    w.writerows(rows)

# 2. Keep only columns where at least one isolate has a non-empty / non-dash call
present_cols = [
    c for c in selected
    if c in ("strain", "species", "ST", "virulence_score", "resistance_score")
    or any(r.get(c, "").strip() not in ("", "-", "NA", "None") for r in rows)
]
with dst_values.open("w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=present_cols, delimiter="\t", extrasaction="ignore")
    w.writeheader()
    w.writerows(rows)
