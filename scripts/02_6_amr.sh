#!/usr/bin/env bash
# independent nucleotide-based AMRFinderPlus and ResFinder screens
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
read_run "$@"
require_dir "$RESFINDER_DB"
if [[ "$RUN_POINTFINDER" == 1 ]]; then require_dir "$POINTFINDER_DB"; fi
stage_setup 02_6_amr
mkdir -p "$STAGE_DIR/amrfinder" "$STAGE_DIR/resfinder"
for s in "${SAMPLES[@]}"; do
 fasta="$(assembly "$s")"; require_file "$fasta"
 out="$STAGE_DIR/amrfinder/${s}.tsv"
 cmd=(amrfinder -n "$fasta" -O Klebsiella_pneumoniae --plus --threads "$THREADS")
 if [[ -n "$AMRFINDER_DB" ]]; then require_dir "$AMRFINDER_DB"; cmd+=(--database "$AMRFINDER_DB"); fi
 record_command "$STAGE_DIR/amrfinder/${s}_command.sh" "${cmd[@]}"
 echo "AMRFinderPlus: $s"
 run_env "$AMRFINDER_ENV" "${cmd[@]}" > "$out" 2> "$RUN_DIR/logs/02_6_amrfinder_${s}.log"
 require_file "$out" # header exists even if no hits
 outdir="$STAGE_DIR/resfinder/$s"
 cmd=(python -m resfinder -ifa "$fasta" -o "$outdir" -s 'Klebsiella pneumoniae' -db_res "$RESFINDER_DB" --acquired -t "$RESFINDER_MIN_ID" -l "$RESFINDER_MIN_COV")
 if [[ "$RUN_POINTFINDER" == 1 ]]; then cmd+=(--point -db_point "$POINTFINDER_DB"); fi
 record_command "$STAGE_DIR/resfinder/${s}_command.sh" "${cmd[@]}"
 echo "ResFinder: $s"
 run_env "$RESFINDER_ENV" "${cmd[@]}" 2>&1 | tee "$RUN_DIR/logs/02_6_resfinder_${s}.log"
 [[ -d "$outdir" ]] || fail "ResFinder results folder missing: $outdir"
 find "$outdir" -type f -size +0c -print -quit | grep -q . || fail "ResFinder output empty for $s"
done
complete_stage 'AMRFinderPlus and ResFinder AMR screening'
