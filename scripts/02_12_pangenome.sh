#!/usr/bin/env bash
# Whole-genome Prokka annotation followed by Panaroo v1.3.0 pangenome analysis.
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
read_run "$@"
stage_setup 02_12_pangenome

mkdir -p "$STAGE_DIR/annotations"
GFFS=()

for s in "${SAMPLES[@]}"; do
  fasta="$(assembly "$s")"; require_file "$fasta"
  dest="$STAGE_DIR/annotations/$s"
  cmd_prokka=(prokka --outdir "$dest" --prefix "$s" \
    --kingdom Bacteria --genus Klebsiella --species pneumoniae \
    --cpus "$THREADS" "$fasta")
  record_command "$STAGE_DIR/annotations/${s}_prokka_command.sh" "${cmd_prokka[@]}"
  echo "Annotating whole genome with Prokka: $s"
  run_env "$PROKKA_ENV" "${cmd_prokka[@]}" 2>&1 | tee "$RUN_DIR/logs/02_12_prokka_${s}.log"
  gff="$dest/$s.gff"
  require_file "$gff"
  GFFS+=("$gff")
done

cmd_panaroo=(panaroo -i "${GFFS[@]}" -o "$STAGE_DIR/panaroo" \
  --clean-mode strict --core_threshold 0.95 -a core -t "$THREADS")
record_command "$STAGE_DIR/panaroo_command.sh" "${cmd_panaroo[@]}"
echo "Running Panaroo on five whole-genome GFFs."
run_env "$PANAROO_ENV" "${cmd_panaroo[@]}" 2>&1 | tee "$RUN_DIR/logs/02_12_panaroo.log"
require_file "$STAGE_DIR/panaroo/gene_presence_absence.csv"

complete_stage 'Prokka annotation and Panaroo pangenome analysis'
