#!/usr/bin/env bash
set -Eeuo pipefail
source "$(dirname "$0")/common.sh"
command -v datasets >/dev/null || fail "NCBI datasets CLI missing; install it or supply verified reference FASTA manually"
command -v python3 >/dev/null || fail "python3 required"
[[ ! -e "$REFERENCE_FASTA" ]] || fail "Reference already exists; will not overwrite $REFERENCE_FASTA"
mkdir -p "$(dirname "$REFERENCE_FASTA")"
tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT
zipfile="$tmpdir/GCF_000240185.1.zip"
datasets download genome accession GCF_000240185.1 --include genome --filename "$zipfile"
python3 - "$zipfile" "$REFERENCE_FASTA" <<'PY'
import zipfile, sys, pathlib, shutil, hashlib
zf=zipfile.ZipFile(sys.argv[1])
members=[x for x in zf.namelist() if x.endswith('.fna') and '/GCF_000240185.1/' in x]
if len(members)!=1: raise SystemExit(f'Expected one pinned-accession genome FASTA; got {members}')
target=pathlib.Path(sys.argv[2])
with zf.open(members[0]) as src, target.open('xb') as dst: shutil.copyfileobj(src,dst)
if target.stat().st_size==0: raise SystemExit('Empty reference genome')
print('Downloaded reference:',target)
print('Dataset member:',members[0])
print('SHA256:', hashlib.sha256(target.read_bytes()).hexdigest())
PY
