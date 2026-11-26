#!/usr/bin/env bash
# supporting ANI species identity against pinned HS11286 reference
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
read_run "$@"
require_file "$REFERENCE_FASTA"
stage_setup 02_4_species_confirmation
mkdir -p "$STAGE_DIR/inputs"
ql="$STAGE_DIR/query_assemblies.list"
: > "$ql"
for s in "${SAMPLES[@]}"; do
  f="$(assembly "$s")"; require_file "$f"
  link="$STAGE_DIR/inputs/${s}.fasta"
  ln -s "$(realpath "$f")" "$link"
  printf '%s\n' "$link" >> "$ql"
done
printf '%s\n' "$REFERENCE_FASTA" > "$STAGE_DIR/reference.list"
cmd=(fastANI --ql "$ql" --rl "$STAGE_DIR/reference.list" -t "$THREADS" -o "$STAGE_DIR/fastani_raw.tsv")
record_command "$STAGE_DIR/command.sh" "${cmd[@]}"
run_env "$FASTANI_ENV" "${cmd[@]}" 2>&1 | tee "$RUN_DIR/logs/02_4_fastani.log"
require_file "$STAGE_DIR/fastani_raw.tsv"
python3 - "$STAGE_DIR/fastani_raw.tsv" "$STAGE_DIR/ani_summary.tsv" "$ANI_THRESHOLD" "${SAMPLES[@]}" <<'PY'
import sys,csv,pathlib
src,dst,threshold,*samples=sys.argv[1:]
threshold=float(threshold)
seen={}
with open(src) as f:
 for row in csv.reader(f, delimiter='\t'):
  if len(row)!=5: raise ValueError(f'Expected 5 FastANI columns, got {row}')
  q,ref,ani,mapped,total=row
  name=pathlib.Path(q).stem
  if name in seen: raise ValueError(f'Duplicate sample {name}')
  ani=float(ani); mapped=int(mapped); total=int(total)
  seen[name]=(ref,ani,mapped,total)
with open(dst,'w',newline='') as f:
 w=csv.writer(f,delimiter='\t')
 w.writerow(['Isolate','reference_accession','ANI_percent','mapped_fragments','total_query_fragments','mapped_fraction','ANI_ge_threshold','call_limitations'])
 for name in samples:
  if name not in seen:
   w.writerow([name,'GCF_000240185.1','','','','','NO_RESULT','No FastANI hit; investigate mapping/fragment cutoff'])
   continue
  ref,ani,mapped,total=seen[name]
  fraction=mapped/total if total else 0
  w.writerow([name,'GCF_000240185.1',f'{ani:.5f}',mapped,total,f'{fraction:.5f}',str(ani>=threshold),'Single-reference ANI is supportive only'])
missing=[s for s in samples if s not in seen]
if missing: print('WARNING no ANI result for:',', '.join(missing))
print('ANI summary:',dst)
PY
complete_stage 'FastANI species comparison'
