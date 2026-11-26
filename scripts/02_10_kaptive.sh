#!/usr/bin/env bash
# Kaptive v3.2.1 K- and O-antigen locus typing for five Klebsiella assemblies.
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
read_run "$@"
stage_setup 02_10_kaptive

mkdir -p "$STAGE_DIR/inputs"
inputs=()
for s in "${SAMPLES[@]}"; do
  f="$(assembly "$s")"; require_file "$f"
  cp -- "$f" "$STAGE_DIR/inputs/${s}.fasta"
  inputs+=("$STAGE_DIR/inputs/${s}.fasta")
done

cmd_k=(kaptive assembly kpsc_k -o "$STAGE_DIR/K_locus.tsv" "${inputs[@]}")
record_command "$STAGE_DIR/kaptive_k_command.sh" "${cmd_k[@]}"
echo "Running Kaptive v3 K-locus typing for ${#inputs[@]} isolates."
run_env "$KAPTIVE_ENV" "${cmd_k[@]}" 2>&1 | tee "$RUN_DIR/logs/02_10_kaptive_K.log"
require_file "$STAGE_DIR/K_locus.tsv"

cmd_o=(kaptive assembly kpsc_o -o "$STAGE_DIR/O_locus.tsv" "${inputs[@]}")
record_command "$STAGE_DIR/kaptive_o_command.sh" "${cmd_o[@]}"
echo "Running Kaptive v3 O-locus typing for ${#inputs[@]} isolates."
run_env "$KAPTIVE_ENV" "${cmd_o[@]}" 2>&1 | tee "$RUN_DIR/logs/02_10_kaptive_O.log"
require_file "$STAGE_DIR/O_locus.tsv"

complete_stage 'Kaptive K- and O-locus typing'
