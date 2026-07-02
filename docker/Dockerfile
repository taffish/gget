FROM python:3.12-slim-bookworm AS builder

ARG GGET_VERSION=0.30.8
ARG GGET_WHEEL_URL=https://files.pythonhosted.org/packages/c6/d8/25b22e25bdd7745808c3a7e47515c0618b202b083a77b0ac4ba0fba15439/gget-0.30.8-py3-none-any.whl
ARG GGET_WHEEL_SHA256=7a1b624389f65bc4a72bfa603448c34738f24f3e52b319393899df36ff9dc598
ARG GGET_SDIST_URL=https://files.pythonhosted.org/packages/fb/93/0620187ea11deff77d9b806b4c60a116e8cd957df5e7b3e730b6c79dc834/gget-0.30.8.tar.gz
ARG GGET_SDIST_SHA256=231e36577bcb83e161396e4e134b565391aa36137e2424969a8a3694526b6cea

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONNOUSERSITE=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV GGET_PYTHON=/opt/gget/python
ENV PYTHONPATH=/opt/gget/python/lib/python3.12/site-packages
ENV PATH=/opt/gget/python/bin:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/sbin:/bin

RUN set -eux; \
    apt-get -o Acquire::Retries=3 update; \
    apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
        ca-certificates \
        curl \
        tar; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/build

RUN set -eux; \
    wheel_file="gget-${GGET_VERSION}-py3-none-any.whl"; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fsSL "${GGET_WHEEL_URL}" -o "${wheel_file}"; \
    echo "${GGET_WHEEL_SHA256}  ${wheel_file}" | sha256sum -c -; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fsSL "${GGET_SDIST_URL}" -o gget.tar.gz; \
    echo "${GGET_SDIST_SHA256}  gget.tar.gz" | sha256sum -c -; \
    python -m pip install --no-cache-dir --root-user-action=ignore --prefix="${GGET_PYTHON}" "./${wheel_file}"; \
    mkdir -p /tmp/gget-src; \
    tar -xzf gget.tar.gz -C /tmp/gget-src --strip-components=1; \
    mkdir -p /opt/gget/share/doc/gget /opt/gget/share/licenses/gget /opt/gget/share/testdata; \
    cp /tmp/gget-src/LICENSE /opt/gget/share/licenses/gget/LICENSE; \
    cp /tmp/gget-src/CITATION.cff /opt/gget/share/doc/gget/CITATION.cff; \
    cp /tmp/gget-src/README.md /opt/gget/share/doc/gget/README.md; \
    cp /tmp/gget-src/pyproject.toml /opt/gget/share/doc/gget/pyproject.toml; \
    { \
      printf "upstream_name=gget\n"; \
      printf "upstream_repo=https://github.com/scverse/gget\n"; \
      printf "upstream_tag=v%s\n" "${GGET_VERSION}"; \
      printf "runtime_source=pypi::gget==%s\n" "${GGET_VERSION}"; \
      printf "wheel_url=%s\n" "${GGET_WHEEL_URL}"; \
      printf "wheel_sha256=%s\n" "${GGET_WHEEL_SHA256}"; \
      printf "sdist_url=%s\n" "${GGET_SDIST_URL}"; \
      printf "sdist_sha256=%s\n" "${GGET_SDIST_SHA256}"; \
      printf "platform_note=Upstream gget bundles Linux x86-64 helper binaries; this TAFFISH image is linux/amd64 only.\n"; \
      printf "cellxgene_extra_bundled=false\n"; \
      printf "online_queries_required_for_most_database_modules=true\n"; \
    } > /opt/gget/share/doc/gget/source.txt

RUN python <<'PY' > /opt/gget/share/doc/gget/pip-freeze.txt
import importlib.metadata as md

rows = []
for dist in md.distributions():
    name = dist.metadata.get("Name")
    if name:
        rows.append((name.lower(), f"{name}=={dist.version}"))
for _, row in sorted(rows):
    print(row)
PY

RUN python <<'PY'
import importlib.util
import pathlib
import shutil

pkg = pathlib.Path(importlib.util.find_spec("gget").origin).resolve().parent
for unused in ("Darwin", "Windows"):
    shutil.rmtree(pkg / "bins" / unused, ignore_errors=True)
for rel in ("Linux/diamond", "Linux/muscle", "Linux/jackhmmer", "Linux/datasets"):
    path = pkg / "bins" / rel
    path.chmod(0o755)

lic_root = pathlib.Path("/opt/gget/share/licenses")
bin_license = pkg / "bins" / "Linux" / "license.txt"
if bin_license.exists():
    (lic_root / "gget-bundled-linux-binaries").mkdir(parents=True, exist_ok=True)
    shutil.copy2(bin_license, lic_root / "gget-bundled-linux-binaries" / "license.txt")

af_dir = pkg / "bins" / "alphafold"
if af_dir.exists():
    (lic_root / "gget-alphafold-support-files").mkdir(parents=True, exist_ok=True)
    for name in ("LICENSE", "NOTICE"):
        src = af_dir / name
        if src.exists():
            shutil.copy2(src, lic_root / "gget-alphafold-support-files" / name)
PY

RUN cat > /opt/gget/share/testdata/gget-smoke.sh <<'EOF'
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
    assert path.exists() and path.is_file(), path
    subprocess.run([str(path), *args], check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
print("bundled-binaries-ok")
PY
}

case "$mode" in
  muscle) run_muscle ;;
  diamond) run_diamond ;;
  binaries) run_binaries ;;
  all)
    run_muscle
    run_diamond
    run_binaries
    ;;
  *)
    echo "unknown gget smoke mode: $mode" >&2
    exit 2
    ;;
esac
EOF

RUN set -eux; \
    chmod 0755 /opt/gget/share/testdata/gget-smoke.sh; \
    find /opt/gget/python/lib/python3.12/site-packages -type d -name '__pycache__' -prune -exec rm -rf '{}' +; \
    find /opt/gget/python/lib/python3.12/site-packages -type d -name 'tests' -prune -exec rm -rf '{}' +; \
    find /opt/gget/python/lib/python3.12/site-packages -type d -name 'test' -prune -exec rm -rf '{}' +; \
    rm -rf /root/.cache /tmp/build /tmp/matplotlib

FROM python:3.12-slim-bookworm

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONNOUSERSITE=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV MPLCONFIGDIR=/tmp/matplotlib
ENV PYTHONPATH=/opt/gget/python/lib/python3.12/site-packages
ENV PATH=/opt/gget/python/bin:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/sbin:/bin

RUN set -eux; \
    for attempt in 1 2 3 4 5; do \
      if apt-get -o Acquire::Retries=3 update \
       && apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
            ca-certificates \
            coreutils \
            curl \
            findutils \
            git \
            grep \
            gzip \
            libc-bin \
            libgomp1 \
            libstdc++6 \
            sed \
            tar \
            zlib1g; then \
        break; \
      fi; \
      if [ "${attempt}" = "5" ]; then exit 1; fi; \
      apt-get clean; \
      rm -rf /var/lib/apt/lists/*; \
      sleep 5; \
    done; \
    rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/gget /opt/gget

RUN set -eux; \
    gget --version 2>&1 | grep -Fx "gget version: 0.30.8" >/dev/null; \
    gget --help 2>&1 | grep -F "Subparser 'opentargets'" >/dev/null; \
    gget setup --help 2>&1 | grep -F "alphafold" >/dev/null; \
    gget mutate --help 2>&1 | grep -F "Mutate nucleotide sequences" >/dev/null; \
    python -c 'import importlib.metadata as md; import gget, pandas, numpy, requests, bs4, lxml, mysql.connector, matplotlib; assert md.version("gget") == "0.30.8"; print(gget.__version__)' | grep -Fx "0.30.8" >/dev/null; \
    /opt/gget/share/testdata/gget-smoke.sh all; \
    pkg_dir="$(python -c 'import importlib.util, pathlib; print(pathlib.Path(importlib.util.find_spec("gget").origin).resolve().parent)')"; \
    ldd "$pkg_dir/bins/Linux/diamond" "$pkg_dir/bins/Linux/muscle" "$pkg_dir/bins/Linux/jackhmmer" "$pkg_dir/bins/Linux/datasets" > /tmp/gget-ldd.txt 2>&1 || true; \
    if grep -F "not found" /tmp/gget-ldd.txt; then exit 1; fi; \
    rm -rf /root/.cache /tmp/matplotlib /tmp/gget-ldd.txt

WORKDIR /root

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=gget
