#!/usr/bin/env bash
# MOB-suite v3.1.9 plasmid reconstruction, replicon typing, and mobility prediction.
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
read_run "$@"
stage_setup 02_8_mobsuite

MOBSUITE_ENV="${MOBSUITE_ENV:-mob_suite_env}"

for s in "${SAMPLES[@]}"; do
  fasta="$(assembly "$s")"; require_file "$fasta"
  dest="$STAGE_DIR/$s"
  if [[ -e "$dest" ]]; then
    fail "Refusing to overwrite existing output: $dest"
  fi
  cmd=(mob_recon -i "$(realpath "$fasta")" -o "$dest" -n "$THREADS")
  record_command "$STAGE_DIR/${s}_command.sh" "${cmd[@]}"
  echo "MOB-suite: $s"
  run_env "$MOBSUITE_ENV" "${cmd[@]}" 2>&1 | tee "$RUN_DIR/logs/02_8_mobsuite_${s}.log"

  # contig_report.txt is always produced; mobtyper_results.txt is only written if plasmids are detected
  require_file "$dest/contig_report.txt"
done

# Consolidate per-isolate mobtyper_results.txt files into a single cohort summary table
python3 - "$STAGE_DIR" "$STAGE_DIR/mobtyper_summary.tsv" "${SAMPLES[@]}" <<'PY'
import sys, pathlib, csv

stage_dir, dst, *samples = sys.argv[1:]
rows = []
header = None

for s in samples:
    rpt = pathlib.Path(stage_dir) / s / "mobtyper_results.txt"
    if not rpt.is_file() or rpt.stat().st_size == 0:
        continue
    with rpt.open(newline="") as f:
        r = csv.reader(f, delimiter="\t")
        h = next(r, None)
        if not h:
            continue
        if header is None:
            header = ["Isolate"] + h
        for row in r:
            rows.append([s] + row)

with open(dst, "w", newline="") as out_f:
    w = csv.writer(out_f, delimiter="\t")
    if header:
        w.writerow(header)
        w.writerows(rows)
    else:
        w.writerow(["Isolate", "status"])
        for s in samples:
            w.writerow([s, "No plasmid replicons reconstructed"])

print("MOB-suite summary:", dst)
PY

complete_stage 'MOB-suite plasmid reconstruction and replicon typing'
