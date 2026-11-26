#!/usr/bin/env bash
# ISEScan v1.7.3 insertion-sequence detection on all five whole-genome assemblies.
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
read_run "$@"
stage_setup 02_9_isescan

for s in "${SAMPLES[@]}"; do
  fasta="$(assembly "$s")"; require_file "$fasta"
  dest="$STAGE_DIR/$s"
  if [[ -e "$dest" ]]; then
    fail "Refusing to overwrite existing output: $dest"
  fi
  mkdir -p "$dest"
  cmd=(isescan.py --seqfile "$(realpath "$fasta")" --output "$dest" --nthread "$THREADS")
  record_command "$dest/${s}_command.sh" "${cmd[@]}"
  echo "ISEScan: $s"
  (
    cd "$dest"
    run_env "$ISESCAN_ENV" "${cmd[@]}"
  ) 2>&1 | tee "$RUN_DIR/logs/02_9_isescan_${s}.log"
  find "$dest" -type f -name '*.tsv' -size +0c -print -quit | grep -q . || \
    fail "No nonempty ISEScan TSV report found under $dest"
done
complete_stage 'ISEScan mobile genetic element screening'
