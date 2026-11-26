#!/usr/bin/env bash
# Kleborate v3 KpSC preset (MLST, resistance, virulence, etc.)
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
read_run "$@"
stage_setup 02_5_mlst_kleborate
mkdir -p "$STAGE_DIR/inputs"
inputs=()
for s in "${SAMPLES[@]}"; do
  f="$(assembly "$s")"; require_file "$f"
  link="$STAGE_DIR/inputs/${s}.fasta"
  ln -s "$(realpath "$f")" "$link"
  inputs+=("$link")
done
cmd=(kleborate -a "${inputs[@]}" -o "$STAGE_DIR/results" -p kpsc --trim_headers)
record_command "$STAGE_DIR/command.sh" "${cmd[@]}"
run_env "$KLEBORATE_ENV" "${cmd[@]}" 2>&1 | tee "$RUN_DIR/logs/02_5_kleborate.log"
require_file "$STAGE_DIR/results/klebsiella_pneumo_complex_output.txt"
# Preserve the full unfiltered output; extracts only present columns for easy review.
python3 "$REPO_DIR/scripts/summarize_kleborate.py" "$STAGE_DIR/results/klebsiella_pneumo_complex_output.txt" "$STAGE_DIR/kleborate_mlst_virulence_summary.tsv"
complete_stage 'Kleborate MLST and locus screening'
