#!/bin/sh
set -eu

mode="${1:-all}"

run_muscle() {
  tmp="/tmp/taf-gget-muscle-$$"
  rm -rf "$tmp"
  mkdir -p "$tmp"
  cat > "$tmp/input.fa" <<'FASTA'
>a
ACGTACGT
>b
ACGTTCGT
FASTA
  gget muscle "$tmp/input.fa" -o "$tmp/out.afa" -q
  test -s "$tmp/out.afa"
  grep -F ">a" "$tmp/out.afa" >/dev/null
  grep -F ">b" "$tmp/out.afa" >/dev/null
  rm -rf "$tmp"
}

run_diamond() {
  tmp="/tmp/taf-gget-diamond-$$"
  rm -rf "$tmp"
  mkdir -p "$tmp"
  gget diamond MKTAYIAKQRQISFVKSHFSRQDILD -ref MKTAYIAKQRQISFVKSHFSRQDILD -o "$tmp/diamond" -q
  test -s "$tmp/diamond/gget_diamond_results.json"
  grep -F "query" "$tmp/diamond/gget_diamond_results.json" >/dev/null
  rm -rf "$tmp"
}

run_binaries() {
  python <<'PY'
import importlib.util
import pathlib
import subprocess

pkg = pathlib.Path(importlib.util.find_spec("gget").origin).resolve().parent
bins = pkg / "bins" / "Linux"
checks = [
    ("diamond", ["version"]),
    ("muscle", ["-version"]),
    ("jackhmmer", ["-h"]),
    ("datasets", ["--help"]),
]
for name, args in checks:
    path = bins / name
    assert path.exists() and path.is_file() and path.stat().st_mode & 0o111, path
    subprocess.run([str(path), *args], check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
print("bundled-binaries-ok")
PY
}

run_datasets() {
  python <<'PY'
import importlib.util
import pathlib
import subprocess

pkg = pathlib.Path(importlib.util.find_spec("gget").origin).resolve().parent
path = pkg / "bins" / "Linux" / "datasets"
result = subprocess.run(
    [str(path), "--help"],
    check=True,
    stdout=subprocess.PIPE,
    stderr=subprocess.STDOUT,
    text=True,
)
assert result.stdout.startswith("datasets is a command-line tool"), result.stdout
print("bundled-datasets-ok")
PY
}

run_elm_contract() {
  tmp="/tmp/taf-gget-elm-contract-$$"
  rm -rf "$tmp"
  mkdir -p "$tmp"
  gget-elm-resources --help 2>&1 | grep -F "Import and verify a user-authorized ELM" >/dev/null
  gget-elm-resources --snapshot-id synthetic-smoke --install-root "$tmp" --dry-run \
    | grep -F '"automatic_download": false' >/dev/null
  if gget-elm-resources --snapshot-id synthetic-smoke --install-root "$tmp" 2>"$tmp/error"; then
    echo "ELM import unexpectedly succeeded without license acknowledgement" >&2
    exit 1
  fi
  grep -F "requires --license-accepted" "$tmp/error" >/dev/null
  rm -rf "$tmp"
}

run_elm_fixture() {
  tmp="/tmp/taf-gget-elm-fixture-$$"
  rm -rf "$tmp"
  mkdir -p "$tmp/source" "$tmp/install"
  cat > "$tmp/source/elm_instances.fasta" <<'EOF'
>sp|SYNTHETIC|synthetic
MKTAYIAKQRQISFVKSHFSRQDILDLWIYHTQGYFP
EOF
  cat > "$tmp/source/elms_classes.tsv" <<'EOF'
# synthetic
# synthetic
# synthetic
# synthetic
# synthetic
Accession	ELMIdentifier	Regex	Description
ELMTEST1	TEST_ELM	A+	Synthetic smoke fixture
EOF
  cat > "$tmp/source/elm_instances.tsv" <<'EOF'
# synthetic
# synthetic
# synthetic
# synthetic
# synthetic
Accession	ELMIdentifier	Primary_Acc	Start	End
ELMI000001	TEST_ELM	SYNTHETIC	1	4
EOF
  cat > "$tmp/source/elm_interaction_domains.tsv" <<'EOF'
ELM identifier	Interaction Domain Id	Interaction Domain Description	Interaction Domain Name
EOF
  gget-elm-resources \
    --snapshot-id synthetic-smoke \
    --source-dir "$tmp/source" \
    --install-root "$tmp/install" \
    --license-accepted
  root="$tmp/install/synthetic-smoke"
  gget-elm-resources --verify-only --resource-root "$root"
  TAFFISH_GGET_ELM_SMOKE_ROOT="$root" gget elm MKTAYIAKQRQISFVKSHFSRQDILDLWIYHTQGYFP -q -o "$tmp/result"
  test -s "$tmp/result/ELM_regex_results.json"
  grep -F "TEST_ELM" "$tmp/result/ELM_regex_results.json" >/dev/null
  if python - "$root/elms_classes.tsv" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
data = path.read_bytes()
path.write_bytes(b"!" + data[1:])
PY
  then
    if gget-elm-resources --verify-only --resource-root "$root" 2>"$tmp/corrupt-error"; then
      echo "corrupted ELM resource unexpectedly verified" >&2
      exit 1
    fi
    grep -F "checksum failed" "$tmp/corrupt-error" >/dev/null
  fi
  rm -rf "$tmp"
}

run_permission_contract() {
  python <<'PY'
import importlib.util
from pathlib import Path

pkg = Path(importlib.util.find_spec("gget").origin).resolve().parent
muscle = (pkg / "gget_muscle.py").read_text()
virus = (pkg / "gget_virus.py").read_text()
alphafold = (pkg / "gget_alphafold.py").read_text()
setup = (pkg / "gget_setup.py").read_text()
assert "and not os.access(muscle_path, os.X_OK):" in muscle
assert "if not os.access(datasets_path, os.X_OK):" in virus
assert "if not os.access(JACKHMMER_BINARY_PATH, os.X_OK):" in alphafold
assert 'os.environ.get("TAFFISH_GGET_ELM_ROOT"' in setup
print("read-only-helper-contract-ok")
PY
}

case "$mode" in
  muscle) run_muscle ;;
  diamond) run_diamond ;;
  binaries) run_binaries ;;
  datasets) run_datasets ;;
  elm-contract) run_elm_contract ;;
  elm-fixture) run_elm_fixture ;;
  permission-contract) run_permission_contract ;;
  all)
    run_muscle
    run_diamond
    run_binaries
    run_datasets
    run_elm_contract
    run_elm_fixture
    run_permission_contract
    ;;
  *)
    echo "unknown gget smoke mode: $mode" >&2
    exit 2
    ;;
esac
