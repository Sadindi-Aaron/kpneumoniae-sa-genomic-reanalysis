#!/usr/bin/env bash
# Run BUSCO (enterobacterales_odb10) on SPAdes assemblies located under Results/
set -Eeuo pipefail

RESULTS_DIR="${1:-Results}"
OUT_DIR="$RESULTS_DIR/02_assemblies_qc/busco"
THREADS=8
ISOLATES=("ERR3569676" "ERR3569677" "ERR3569679" "SRR21901333" "SRR21901335")

mkdir -p "$OUT_DIR"

for SAMPLE in "${ISOLATES[@]}"; do
    # Locate SPAdes output under Results/ (handles either <SAMPLE>/contigs.fasta or <SAMPLE>.fasta)
    FASTA=$(find "$RESULTS_DIR" -type f \( -path "*/${SAMPLE}/contigs.fasta" -o -name "${SAMPLE}.fasta" \) | head -n 1)

    if [[ -z "$FASTA" ]]; then
        echo "ERROR: Could not find SPAdes assembly for $SAMPLE under $RESULTS_DIR" >&2
        exit 1
    fi

    echo "Running BUSCO on $SAMPLE ($FASTA)..."
    busco -i "$FASTA" \
          -o "$SAMPLE" \
          -l enterobacterales_odb10 \
          -m genome \
          -c "$THREADS" \
          --out_path "$OUT_DIR"
done

# Generate consolidated summary table in Results/02_assemblies_qc/
python3 - "$OUT_DIR" "$RESULTS_DIR/02_assemblies_qc/busco_summary.tsv" "${ISOLATES[@]}" <<'PY'
import sys, re, pathlib, csv

out_dir, dst, *samples = sys.argv[1:]
pattern = re.compile(r"C:([\d.]+)%\[S:([\d.]+)%,D:([\d.]+)%\],F:([\d.]+)%,M:([\d.]+)%,n:(\d+)")

with open(dst, "w", newline="") as f:
    w = csv.writer(f, delimiter="\t")
    w.writerow(["Isolate", "Lineage", "Total_BUSCOs", "Complete_pct", "Single_copy_pct", "Duplicated_pct", "Fragmented_pct", "Missing_pct", "BUSCO_notation"])
    for s in samples:
        txt = pathlib.Path(out_dir) / s / f"short_summary.specific.enterobacterales_odb10.{s}.txt"
        m = pattern.search(txt.read_text())
        if m:
            comp, single, dup, frag, miss, total = m.groups()
            w.writerow([s, "enterobacterales_odb10", total, comp, single, dup, frag, miss, m.group(0)])

print("Saved:", dst)
PY
