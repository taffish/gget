FROM python:3.12-slim-bookworm@sha256:44cf1793efa7c7a476bb0f2cff81443f4a072c90c1cb127e2924933daa3e8c64 AS builder

ARG GGET_VERSION=0.30.9
ARG GGET_APP_RELEASE=0.30.9-r1
ARG GGET_WHEEL_URL=https://files.pythonhosted.org/packages/0c/b5/a883ef79e569ff8a240e4b744e898b39faf1f8a64a12bed1b18bd0c31b87/gget-0.30.9-py3-none-any.whl
ARG GGET_WHEEL_SHA256=b820e5db085282ef681d7dadbabbbda9377214adcaa740238cb0ce783b4eb52b
ARG GGET_SDIST_URL=https://files.pythonhosted.org/packages/1c/1f/a06216b06703cb8e95a7f4d304cade1566da203ccab6010b77c67346daa1/gget-0.30.9.tar.gz
ARG GGET_SDIST_SHA256=62777169e2c0385fd56ddad30c2303a742ab28bbcd1d0ad54a56d758cccdd5f8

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
COPY docker/requirements.lock /tmp/build/requirements.lock

RUN set -eux; \
    wheel_file="gget-${GGET_VERSION}-py3-none-any.whl"; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fsSL "${GGET_WHEEL_URL}" -o "${wheel_file}"; \
    echo "${GGET_WHEEL_SHA256}  ${wheel_file}" | sha256sum -c -; \
    curl --retry 5 --retry-delay 2 --retry-all-errors -fsSL "${GGET_SDIST_URL}" -o gget.tar.gz; \
    echo "${GGET_SDIST_SHA256}  gget.tar.gz" | sha256sum -c -; \
    python -m pip install --no-cache-dir --root-user-action=ignore --prefix="${GGET_PYTHON}" --only-binary=:all: --no-binary=bravado --require-hashes -r requirements.lock; \
    python -m pip install --no-cache-dir --root-user-action=ignore --prefix="${GGET_PYTHON}" --no-index --no-deps "./${wheel_file}"; \
    python -m pip check; \
    mkdir -p /tmp/gget-src; \
    tar -xzf gget.tar.gz -C /tmp/gget-src --strip-components=1; \
    mkdir -p /opt/gget/bin /opt/gget/share/doc/gget /opt/gget/share/licenses/gget /opt/gget/share/licenses/elm /opt/gget/share/testdata; \
    cp requirements.lock /opt/gget/share/doc/gget/; \
    cp /tmp/gget-src/LICENSE /opt/gget/share/licenses/gget/LICENSE; \
    cp /tmp/gget-src/CITATION.cff /opt/gget/share/doc/gget/CITATION.cff; \
    cp /tmp/gget-src/README.md /opt/gget/share/doc/gget/README.md; \
    cp /tmp/gget-src/pyproject.toml /opt/gget/share/doc/gget/pyproject.toml; \
    { \
      printf "upstream_name=gget\n"; \
      printf "upstream_repo=https://github.com/scverse/gget\n"; \
      printf "upstream_tag=v%s\n" "${GGET_VERSION}"; \
      printf "taffish_release=%s\n" "${GGET_APP_RELEASE}"; \
      printf "runtime_source=pypi::gget==%s\n" "${GGET_VERSION}"; \
      printf "cli_patch=main.py: unwrap a single Bgee ortholog ID only\n"; \
      printf "wheel_url=%s\n" "${GGET_WHEEL_URL}"; \
      printf "wheel_sha256=%s\n" "${GGET_WHEEL_SHA256}"; \
      printf "sdist_url=%s\n" "${GGET_SDIST_URL}"; \
      printf "sdist_sha256=%s\n" "${GGET_SDIST_SHA256}"; \
      printf "platform_note=Upstream gget bundles Linux x86-64 helper binaries; this TAFFISH image is linux/amd64 only.\n"; \
      printf "search_extra_bundled=true\n"; \
      printf "cbio_search_client_bundled=true\n"; \
      printf "gpt_client_bundled=true\n"; \
      printf "cellxgene_extra_bundled=false\n"; \
      printf "online_queries_required_for_most_database_modules=true\n"; \
    } > /opt/gget/share/doc/gget/source.txt; \
    { \
      printf "ELM data is not bundled or automatically downloaded.\n"; \
      printf "Official terms: http://elm.eu.org/media/Elm_academic_license.pdf\n"; \
      printf "Packaging-audit license SHA256: 6db35458b887e6ee24631355cfaff92fe1caeb209cae5abb2a791a37cd18f535\n"; \
      printf "The user must accept the official terms and obtain the four database files before import.\n"; \
    } > /opt/gget/share/licenses/elm/RESOURCE-LICENSE-NOTICE.txt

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

RUN python <<'PY'
from pathlib import Path

package = Path("/opt/gget/python/lib/python3.12/site-packages/gget")


def replace_once(relative: str, old: str, new: str) -> None:
    path = package / relative
    text = path.read_text()
    if text.count(old) != 1:
        raise SystemExit(f"unexpected upstream patch context in {relative}")
    path.write_text(text.replace(old, new))


replace_once(
    "main.py",
    """        bgee_results: pd.DataFrame = bgee(
            args.ens_id,""",
    """        bgee_results: pd.DataFrame = bgee(
            args.ens_id[0] if args.type == "orthologs" and len(args.ens_id) == 1 else args.ens_id,""",
)
replace_once(
    "gget_setup.py",
    'ELM_FILES = os.path.join(PACKAGE_PATH, "elm_files")',
    'ELM_FILES = os.environ.get("TAFFISH_GGET_ELM_ROOT", os.path.join(PACKAGE_PATH, "elm_files"))',
)
replace_once(
    "gget_muscle.py",
    '''    if platform.system() != "Windows":
        # Assign read, write, and execute permission to muscle binary
        with subprocess.Popen(
            ["chmod", "755", muscle_path],
            stderr=subprocess.PIPE,
        ) as process_1:
            stderr_1 = process_1.stderr.read().decode("utf-8")
            # Log the standard error if it is not empty
            if stderr_1:
                sys.stderr.write(stderr_1)
        # Exit system if the subprocess returned with an error
        if process_1.wait() != 0:
            return
''',
    '''    if platform.system() != "Windows" and not os.access(muscle_path, os.X_OK):
        # Preserve upstream repair behavior only when the binary lacks an execute bit.
        with subprocess.Popen(
            ["chmod", "755", muscle_path],
            stderr=subprocess.PIPE,
        ) as process_1:
            stderr_1 = process_1.stderr.read().decode("utf-8")
            if stderr_1:
                sys.stderr.write(stderr_1)
        if process_1.wait() != 0:
            return
''',
)
replace_once(
    "gget_virus.py",
    '''        try:
            os.chmod(datasets_path, os.stat(datasets_path).st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)
        except OSError as e:
''',
    '''        try:
            if not os.access(datasets_path, os.X_OK):
                os.chmod(datasets_path, os.stat(datasets_path).st_mode | stat.S_IXUSR | stat.S_IXGRP | stat.S_IXOTH)
        except OSError as e:
''',
)
replace_once(
    "gget_alphafold.py",
    '''        ## Manage permissions to jackhmmer binary
        command = f"chmod 755 {JACKHMMER_BINARY_PATH}"
        with subprocess.Popen(command, shell=True, stderr=subprocess.PIPE) as process:
            stderr = process.stderr.read().decode("utf-8")
        # Exit system if the subprocess returned with an error
        if process.wait() != 0:
            if stderr:
                # Log the standard error if it is not empty
                sys.stderr.write(stderr)
            logger.error("Giving chmod 755 permissions to jackhmmer binary failed.")
            return
''',
    '''        ## Manage permissions to jackhmmer binary only when installation left it non-executable.
        if not os.access(JACKHMMER_BINARY_PATH, os.X_OK):
            command = f"chmod 755 {JACKHMMER_BINARY_PATH}"
            with subprocess.Popen(command, shell=True, stderr=subprocess.PIPE) as process:
                stderr = process.stderr.read().decode("utf-8")
            if process.wait() != 0:
                if stderr:
                    sys.stderr.write(stderr)
                logger.error("Giving chmod 755 permissions to jackhmmer binary failed.")
                return
''',
)
PY

COPY docker/gget-wrapper /opt/gget/bin/gget
COPY docker/gget-elm-resources /opt/gget/bin/gget-elm-resources
COPY docker/gget-smoke.sh /opt/gget/share/testdata/gget-smoke.sh

RUN set -eux; \
    chmod 0755 /opt/gget/bin/gget /opt/gget/bin/gget-elm-resources /opt/gget/share/testdata/gget-smoke.sh; \
    mkdir -p /resource-install /resources/gget/elm; \
    python -m py_compile \
      /opt/gget/python/lib/python3.12/site-packages/gget/main.py \
      /opt/gget/python/lib/python3.12/site-packages/gget/gget_setup.py \
      /opt/gget/python/lib/python3.12/site-packages/gget/gget_muscle.py \
      /opt/gget/python/lib/python3.12/site-packages/gget/gget_virus.py \
      /opt/gget/python/lib/python3.12/site-packages/gget/gget_alphafold.py \
      /opt/gget/bin/gget-elm-resources; \
    rm -rf /opt/gget/bin/__pycache__; \
    find /opt/gget/python/lib/python3.12/site-packages -type d -name '__pycache__' -prune -exec rm -rf '{}' +; \
    find /opt/gget/python/lib/python3.12/site-packages -type d -name 'tests' -prune -exec rm -rf '{}' +; \
    find /opt/gget/python/lib/python3.12/site-packages -type d -name 'test' -prune -exec rm -rf '{}' +; \
    rm -rf /root/.cache /tmp/build /tmp/matplotlib

FROM python:3.12-slim-bookworm@sha256:44cf1793efa7c7a476bb0f2cff81443f4a072c90c1cb127e2924933daa3e8c64

ENV DEBIAN_FRONTEND=noninteractive
ENV PYTHONNOUSERSITE=1
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV MPLBACKEND=Agg
ENV MPLCONFIGDIR=/tmp/matplotlib
ENV PYTHONPATH=/opt/gget/python/lib/python3.12/site-packages
ENV PATH=/opt/gget/bin:/opt/gget/python/bin:/usr/local/bin:/usr/local/sbin:/usr/sbin:/usr/bin:/sbin:/bin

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
    mkdir -p /resource-install /resources/gget/elm; \
    python -c 'import importlib.metadata as md; assert md.version("gget") == "0.30.9"; md.version("mysql-connector-python")'

WORKDIR /tmp

ENV TAFFISH_ENV=TAFFISH
ENV TAFFISH_NAME=gget
