#!/bin/sh
set -eu

mode="${1:-all}"
tmp=$(mktemp -d /tmp/taf-gget-elm-smoke.XXXXXXXX)
stage="$mode"
log=
finish() {
  status=$?
  trap - EXIT
  if [ "$status" -ne 0 ]; then
    printf 'smoke-stage=%s exit=%s\n' "$stage" "$status" >&2 || :
    if [ -n "$log" ] && [ -f "$log" ]; then
      tail -c 4096 "$log" >&2 || :
    fi
  fi
  if ! rm -rf -- "$tmp" && [ "$status" -eq 0 ]; then status=1; fi
  exit "$status"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

run_version() {
  stage=version
  log="$tmp/version"
  gget --version > "$log"
  test "$(cat "$log")" = 'gget version: 0.30.9'
}

run_options() {
  stage=main-help
  log="$tmp/main"
  gget --help > "$log" 2>&1
  grep -F opentargets "$log" >/dev/null
  stage=setup-help
  log="$tmp/setup"
  gget setup --help > "$log" 2>&1
  grep -F alphafold "$log" >/dev/null
  grep -F search "$log" >/dev/null
  stage=mutate-help
  log="$tmp/mutate"
  gget mutate --help > "$log" 2>&1
  grep -i 'mutate' "$log" >/dev/null
  stage=bgee-dispatch
  log=
  python <<'PY'
import importlib
import sys
from unittest.mock import patch

cli = importlib.import_module("gget.main")
for options, ids, expected in [
    ([], ["a"], "a"),
    (["--type", "orthologs"], ["a"], "a"),
    ([], ["a", "b"], ["a", "b"]),
    (["--type", "expression"], ["a"], ["a"]),
    (["--type", "expression"], ["a", "b"], ["a", "b"]),
]:
    with patch.object(sys, "argv", ["gget", "bgee", *ids, *options]), patch.object(
        cli, "bgee", side_effect=StopIteration
    ) as dispatch:
        try:
            cli.main()
        except StopIteration:
            pass
        assert dispatch.call_count == 1 and dispatch.call_args.args == (expected,)
        assert dispatch.call_args.kwargs["type"] == (options[-1] if options else "orthologs")
PY
}

run_muscle() {
  stage=muscle
  log=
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
}

run_diamond() {
  stage=diamond
  log=
  gget diamond MKTAYIAKQRQISFVKSHFSRQDILD -ref MKTAYIAKQRQISFVKSHFSRQDILD -o "$tmp/diamond" -q
  test -s "$tmp/diamond/gget_diamond_results.json"
  grep -F "query" "$tmp/diamond/gget_diamond_results.json" >/dev/null
}

run_binaries() {
  stage=binaries
  log=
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
    p = subprocess.run([str(path), *args], stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if p.returncode:
        import sys
        sys.stderr.buffer.write(p.stdout[-4096:])
        sys.exit(p.returncode if p.returncode > 0 else 128 - p.returncode)
print("bundled-binaries-ok")
PY
}

run_datasets() {
  stage=datasets
  log=
  python <<'PY'
import importlib.util
import pathlib
import subprocess

pkg = pathlib.Path(importlib.util.find_spec("gget").origin).resolve().parent
path = pkg / "bins" / "Linux" / "datasets"
result = subprocess.run(
    [str(path), "--help"],
    stdout=subprocess.PIPE,
    stderr=subprocess.STDOUT,
    text=True,
)
if result.returncode:
    import sys
    print(result.stdout[-4096:], file=sys.stderr)
    sys.exit(result.returncode if result.returncode > 0 else 128 - result.returncode)
assert result.stdout.startswith("datasets is a command-line tool"), result.stdout[:400]
print("bundled-datasets-ok")
PY
}

run_elm_contract() {
  stage=resource-help
  log="$tmp/resource-help"
  gget-elm-resources --help >"$log" 2>&1
  grep -F "Import and verify a user-authorized ELM" "$log" >/dev/null
  stage=resource-plan
  log="$tmp/plan"
  gget-elm-resources --snapshot-id synthetic-smoke --install-root "$tmp" --dry-run >"$log" 2>&1
  grep -F '"automatic_download": false' "$log" >/dev/null
  stage=resource-terms
  log="$tmp/error"
  if gget-elm-resources --snapshot-id synthetic-smoke --install-root "$tmp" 2>"$tmp/error"; then
    echo "ELM import unexpectedly succeeded without license acknowledgement" >&2
    exit 1
  fi
  grep -F "requires --license-accepted" "$tmp/error" >/dev/null
}

run_elm_fixture() {
  stage=elm-fixture
  log=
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
    stage=resource-corruption
    log="$tmp/corrupt-error"
    if gget-elm-resources --verify-only --resource-root "$root" 2>"$tmp/corrupt-error"; then
      echo "corrupted ELM resource unexpectedly verified" >&2
      exit 1
    fi
    grep -F "checksum failed" "$tmp/corrupt-error" >/dev/null
    stage=resource-refusal
    log="$tmp/refused"
    if TAFFISH_GGET_ELM_SMOKE_ROOT="$root" gget --version >"$tmp/refused" 2>&1; then
      echo "CLI accepted a damaged database" >&2
      exit 1
    fi
    grep -F "checksum failed" "$tmp/refused" >/dev/null
  fi
}

run_permission_contract() {
  stage=permission-contract
  log=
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
  version) run_version ;;
  options) run_options ;;
  muscle) run_muscle ;;
  diamond) run_diamond ;;
  binaries) run_binaries ;;
  datasets) run_datasets ;;
  elm-contract) run_elm_contract ;;
  elm-fixture) run_elm_fixture ;;
  permission-contract) run_permission_contract ;;
  all)
    run_version
    run_options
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
