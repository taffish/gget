# gget

gget retrieves gene records from genomic reference databases and can align sequences from a local FASTA file.

gget is developed by the [gget project](https://pachterlab.github.io/gget). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `gget` · `0.30.9-r1`

📖 **Usage guide** — See how to install and use this version on [TAFFISH Hub](https://taffish.github.io/en/apps/gget/0.30.9-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/gget) and [GHCR](https://github.com/taffish/gget/pkgs/container/gget).

**[Installation](#installation) · [Data and Databases](#data-and-databases) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

**gget 0.30.9** provides `gget` for the command line and `import gget` through `python` in **Python 3.12.16**. See the [locked dependencies](docker/requirements.lock). Most queries send data to online services.

Choose `gget-elm-resources` after the launcher for separately prepared ELM data. KEGG diagrams require the absent `pykegg` dependency.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`.

```sh
taf update
taf install gget 0.30.9-r1
```

## Data and Databases

<details>
<summary>Reusing local ELM data</summary>

ELM is a restricted reference database. Review the [official ELM terms](http://elm.eu.org/media/Elm_academic_license.pdf)
and obtain authorization **before** acquiring or importing the files. The
helper never downloads them or accepts the terms for you. A local manifest
does not confer rights or authenticate the original source. Do not redistribute
snapshots; confirm that the number of copies, users and intended use are permitted.
Keep personal data in a private parent directory. Site sharing needs separate
authorization. No ELM data is in this image.

#### Prepare once

Use a stable, descriptive local ID (1–64 ASCII letters, digits, dots, underscores
or hyphens, starting with a letter or digit). A snapshot is one whole set.
Place exactly these four nonempty, regular, unlinked files under `./elm-source`:

- `elm_instances.fasta`
- `elms_classes.tsv`
- `elm_instances.tsv`
- `elm_interaction_domains.tsv`

Use a trusted, direct source path, not a symlink. Keep the installation parent
outside the working directory. Use a physical absolute host directory without
whitespace, commas, colons or glob characters. Choose one backend as shown below.

```sh
db="$HOME/.local/share/taffish/databases/gget/elm"
mkdir -p -m 700 "$db"
export TAFFISH_GGET_ELM_DB_INSTALL_ROOT="$db"
taf-gget gget-elm-resources --snapshot-id sample-1 --source-dir ./elm-source --dry-run
# Only after accepting the applicable license and checking the plan:
taf-gget gget-elm-resources --snapshot-id sample-1 --source-dir ./elm-source --license-accepted
unset TAFFISH_GGET_ELM_DB_INSTALL_ROOT
```

The dry run prints a JSON plan with per-file sizes and SHA-256 digests if a
source is supplied. Without it, the plan only lists requirements. Keep space
for an additional complete copy plus filesystem overhead on the destination
volume. A full install checks the actual writable `/resource-install` bind,
locks the installation parent and verifies a private staging copy before atomic
promotion. Use a filesystem supporting directory locks and Linux `renameat2`.
The snapshot includes a JSON manifest (`TAFFISH_ELM_MANIFEST.json`), a TSV
inventory (`TAFFISH_ELM_INVENTORY.tsv`) and `TAFFISH_ELM_READY`. A marker
alone proves nothing about the contents.

Rerun the same import to reuse an intact identical copy. A different source
needs a new ID, preferably, or `--force` to exchange a verified snapshot.
Back it up first: this replaces the old copy. A damaged or incompatible
destination is never repaired by force. Preserve it for diagnosis and import
into a new ID. After interruption, verify the published path and restart the
local copy if needed; this is not byte-range resume. An interrupted exchange
can leave a hidden staging or previous directory. Check its contents and
ownership separately. The helper does not sweep unknown directories.

#### Select and check

```sh
export TAFFISH_GGET_ELM_DB_SNAPSHOT=sample-1
taf-gget gget-elm-resources --verify-only --resource-root /resources/gget/elm --snapshot-id sample-1
taf-gget gget elm --help
taf-gget gget elm MKTAYIAKQRQISFVKSHFSRQDILDLWIYHTQGYFP --quiet --out "pair json"
unset TAFFISH_GGET_ELM_DB_SNAPSHOT
```

The `gget elm` example with `--out` uses synthetic text. Replace it with
a single plain protein string, not a file or an accession. Work in a fresh writable
directory separate from the snapshot. The two files are
`ELM_ortho_results.json` and `ELM_regex_results.json`. With `--csv`,
both use the `.csv` extension instead. Existing files can be replaced
independently; check both after an interruption. Without `--out`, stdout
contains two consecutive JSON arrays or two CSV tables with separate
headers, in the same order. Either result can be empty. The separate
accession mode can contact an external service.

The wrapper searches the named subdirectory under these roots, in order:

1. `$HOME/.local/share/taffish/databases/gget/elm`
2. `/usr/local/share/taffish/databases/gget/elm`
3. `/opt/taffish/databases/gget/elm`

The first existing candidate must be valid. No ID means no lookup. For a
nonstandard location, set `TAFFISH_GGET_ELM_DB_PATH` to the **snapshot**
directory; this overrides ID lookup. Use `TAFFISH_GGET_ELM_DB_AUTO_MOUNT=0`
to disable both selectors. Unset the separate installation variable to remove
write access. Do not give a process a second writable path to the same files.

A selected directory is bound read-only at `/resources/gget/elm`. The launcher
prechecks structure; the `gget` executable verifies the full v1 inventory,
identity and hashes before dispatch, including the requested ID for a named
lookup. This includes compatible v1 snapshots produced by 0.30.8-r2. For
Python scripts, use the explicit verification command first: direct Python
calls do not run the CLI preflight. `--quick` skips member rehashing and
cannot detect same-size edits. Local ELM access does not disable unrelated
network calls. Do not use upstream `setup elm` to manage these snapshots;
upstream setup has its own download behavior and is not the verified importer.

If the license permits site sharing, an administrator can import a snapshot
once under an approved site root. Keep write access private. Give authorized
ordinary users read-only access and permission to traverse the parent.
Snapshot directories use 0755 and files use 0644. Restrict access at the
parent directory as well as through the container mount.

</details>

## Quick Start

Provide a multi-record FASTA named `sequences.fa`. Keep the extension so gget recognizes the local file, and reserve a new `aligned.afa` path.

```sh
taf-gget-v0.30.9-r1 gget muscle sequences.fa -o aligned.afa
```

Open `aligned.afa` to inspect the FASTA alignment written by MUSCLE.

## Usage

<details>
<summary>Using the installed command</summary>

```sh
taf-gget --help
taf-gget -- --version
taf-gget -- --help
taf-gget gget search --help
taf-gget gget info --help
taf-gget gget muscle sequences.fa -o aligned.afa
taf-gget python inspect_env.py
```

`--help`, `--version` and `--compile` are launcher operations. Use `--` for
options sent to the default program. To select a module, spell out `gget`:
both `taf-gget search` and `taf-gget -- search` request a separate executable
called `search`. Run only trusted scripts. The [interface](docs/interface.cwl)
covers selected CLI tasks. The native menu also lists commands such as
`mutate` and `virus` that have no data-entry forms or tested examples in this
package. Check service access and dependencies separately.

#### Local tables, plots and comparisons

- A local COSMIC search chooses a group of columns based on the path
  received by the program. If that path contains `CancerMutationCensus_AllData`,
  the default project is `cancer`. Otherwise it is `other`. Check the headers
  and choose the matching project explicitly if needed. The project also
  affects filenames generated inside an output directory.
- Cached plots allow a custom title and resolution. The form requires a
  directory and PNG filename even when the plot uses a generated title.
- The local comparison forms expose the sensitivity preset and thread
  count. In the two-file form a database prefix keeps a file on disk even
  when results go to the terminal. Check the derived `.dmnd` filename for
  conflicts before proceeding. A prefix can place that file outside the
  report directory.

#### Look up public records

These examples send a public search term or identifier to external services.
Check provider terms first. Run file examples in a new working directory:
an existing output file can be replaced without a prompt.

```sh
taf-gget gget search ACTB --species human --limit 2 --quiet
taf-gget gget info ENSG00000075624 --ncbi --uniprot --quiet
taf-gget gget info ENSG00000075624 --ncbi --uniprot --csv --out actb.csv
taf-gget gget bgee ENSG00000075624 --quiet
taf-gget gget bgee ENSG00000075624 ENSG00000111640 --type expression --quiet
```

Search returns text matches, which can include other symbols. Check the
returned identifiers, not the order of hits. For `info`, the two switches
**disable** NCBI and UniProt respectively; omit them to request both.
The `info` example with `--out actb.csv` saves a table instead of printing
JSON. A provider can return incomplete or empty records. Check the requested
IDs and the contents of any new file, not just the exit code or a file left
by an earlier run.

Bgee defaults to orthologs for **one** gene. For expression calls, specify
`--type expression` and supply one or more IDs from the same species.
The two operations return different records.

#### Find public studies

```sh
taf-gget gget cbio search melanoma
taf-gget gget cbio search melanoma breast
```

The client reads public study metadata from cBioPortal. It matches **any**
supplied fragment against lowercased study names (before the first opening
parenthesis) and cancer type IDs. Use lowercase terms. The client skips the
mixed type and prints a sorted JSON array of study IDs on stdout. A selected
type can bring in additional studies whose names do not contain the keyword.
Check stderr for client errors before interpreting `[]`. Catalog contents and
access can change. Plotting a local study uses separate inputs.

#### Check client availability

The image includes the MySQL connector, `bravado` 12.0.1 and `openai` 0.28.1.
You can check imports without contacting a service. Save these lines as
`inspect_env.py` and run `taf-gget python inspect_env.py` in that directory.

```python
from importlib.metadata import version
import bravado, mysql.connector, openai

for name in ("mysql-connector-python", "bravado", "openai"):
    print(name, version(name))
```

For ordinary queries, skip `setup`. Even for a bundled client,
`taf-gget gget setup search` requests an install or upgrade. The same applies
to `cbio` and `gpt`. Run such commands only in a disposable environment.
Read stderr and verify imports afterwards. Setup can report an installation
error and still exit with status zero. Its `--out` option only applies to the
separate raw ELM downloader. Use the snapshot helper below for local data.

The legacy `gpt` module takes a prompt and a positional key. Upstream no
longer actively maintains it. Use `taf-gget gget gpt --help` for the CLI.
**Do not place real keys in shared forms or scripts.** A key can appear in
process listings, history, saved jobs and logs. The examples in the interface
contain dummy values. A live request sends the prompt to an external service,
requires an account and can incur charges. Model access is unverified.
A successful reply goes to stdout with an extra newline or replaces the
file named by `--out` without that added newline. A missing parent directory
can cause an error after the request. An empty output path suppresses both
destinations.

#### Before using BLAST or BLAT

Both clients send query data to a third party, even when you supply a local
file. Keep private data out of both commands. Check the provider's access
rules before submitting anything.

- **BLAST (NCBI).** [NCBI's client guidelines](https://blast.ncbi.nlm.nih.gov/doc/blast-help/developerinfo.html)
  specify request and polling intervals and ask for `tool` and `email`.
  gget 0.30.9 sends a User-Agent but does not supply those two parameters
  or expose CLI options for them.
- **BLAT (UCSC).** The client sends the query in the URL of the `hgBlat`
  service and truncates it to 8,000 characters. UCSC ended open automated
  access in 2025. See the [BLAT FAQ](https://genome.ucsc.edu/FAQ/FAQblat.html)
  for access requests. The [UCSC REST API](https://genome.ucsc.edu/goldenPath/help/api.html)
  uses a separate endpoint with a key. This CLI does not use that endpoint
  or accept its key.

**How the clients interpret input.** Both treat an argument without a dot
as query text. A filename without a dot can therefore be sent as the query
itself. A dot anywhere in the argument triggers a path check. The path must
contain the lowercase text `.fa` or `.txt` anywhere, including in a directory
name. Both clients parse the entire file as FASTA before selecting the first
record for submission. A malformed later record can stop the request.

**When output appears.** Both clients print results as JSON by default.
`--csv` selects CSV. A nonempty `--out` path sends the result to a file.
An empty string selects stdout and a single dash names a file.
The CLI creates missing parent directories and can overwrite an existing file. If the client returns no result, the CLI can
finish without creating a directory or file and leave an old file untouched.
Use a fresh path, read the diagnostics and check the new contents.

The packaged clients retain the upstream network behavior. Offline tests
used simulated replies to check text and file input, JSON and CSV output,
and empty responses. Live access through either client remains unverified.

#### Work with local files

Keep inputs and outputs under the mounted working directory. Use a multi-record
FASTA with an extension: the upstream local file test looks for a dot in the
path. With `-o` or `--out`, MUSCLE writes an aligned FASTA and can replace
existing data. Give it a fresh destination, never the input. Without that flag
the observed output was colored terminal text, not a reusable alignment file.
`-q` reduces gget messages; the underlying program can still write to stderr.
For a minimal version check, a local `inspect_env.py` can contain the following.

```python
import gget
print(gget.__version__)
```

Database modules accept identifiers, species or free text. Depending on the
module, results include terminal text, tables, JSON or files in the selected
directory. Check `taf-gget gget MODULE --help` before sending any data.
Accounts, fees, network access and data-use rules are external; avoid sending
private inputs or putting credentials in arguments or shell history.

</details>

### Migration from 0.30.8-r2

- Upstream made the MySQL connector optional. This image keeps the search
  dependency installed and pinned; no setup step is needed to import it.
- Transcript nucleotide results now represent spliced cDNA rather than a
  genomic span. This also affects transcript isoforms. Gene IDs retain their
  genomic interpretation. Compare results with the correct reference version.
- Upstream adjusted metadata lookups, uses HTTPS for Ensembl REST and retries
  transient service failures. Retries do not guarantee remote availability.

### Contents and limits

The [Dockerfile](docker/Dockerfile) verifies the official wheel and source
distribution and installs the wheel under Python 3.12 with [locked dependencies](docker/requirements.lock).
The upstream tag resolves to `1ff187b936780c1e114e7539c1404ffeb2c04e20`.
See `/opt/gget/share/doc/gget/source.txt`, `requirements.lock` and
`pip-freeze.txt` inside the image. The runtime keeps Linux MUSCLE, DIAMOND,
jackhmmer and NCBI datasets under the package; these are internal helpers,
not separate commands promised on `PATH`.

The packaging retains the ELM directory override and avoids rewriting the
permissions of three already-executable helper binaries on a read-only root.
These are filesystem adaptations, not changes to analytical methods. Other
platform binaries, build inputs, package test directories and install caches
are excluded. The largest parts are gget
itself, the search connector, numerical libraries and plotting dependencies.

Online lookups and project downloads are not local database installations.
For `gget ref`, a saved list of links or metadata does not prove that the
files were downloaded. The CLI writes that list before starting any requested
transfers. Use a fresh directory and check the files against the provider's
records before reuse.

For `gget enrichr`, omit `--kegg_out` to get the results table. The optional
KEGG diagram requires `pykegg`, which is not installed in this container.
If you request the diagram, the command can exit with status 0 without
writing **either** the table or the diagram. Check stderr and the new files.

Cellxgene and AlphaFold need additional software or data outside this
image. Use a separate environment for those dependencies. Changes made
inside a disposable container do not update the image. The image includes
no production databases, credentials or model weights. The lock covers
runtime dependencies. Among those locked dependencies, only `bravado` builds from source.
The isolated build tools and Debian package updates can change over time.

For `gget cbio plot`, the interface covers static PNGs from a complete local
cache. Supply the cache parent as `--data_dir`. For each study ID its folder
must already contain `mutations.txt`, `clinical_patient.txt`,
`clinical_sample.txt`, `cna.txt` and `sv.txt`. Use a fresh figure directory
and a plain PNG filename. Missing files can trigger external requests,
prompts or writes. File presence alone does not verify contents or access
rights. The local plot does not require the study search client.

#### Bgee command-line compatibility patch

Upstream 0.30.9 parses positional IDs as a list but rejects lists for
ortholog queries. The [packaging patch](docker/Dockerfile) changes one
argument at the `bgee()` call in `gget/main.py`: only for `orthologs`
(default or explicit), a one-element list becomes its single string.
Multiple IDs still reach the upstream rejection. Expression mode keeps
its list even for one ID. This does not modify the Python API, requests,
analysis methods or result formatting.

### TAFFISH help

```sh
taf-gget-v0.30.9-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/gget/0.30.9-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

The local alignment example reads a multi-record FASTA file and can display the alignment in color when no output file is specified. Most database queries send data to external services. Search and record lookups return JSON by default, with CSV available for tables.

## Technical Details

Release: [v0.30.9-r1](https://github.com/taffish/gget/tree/v0.30.9-r1) · [Package manifest](https://github.com/taffish/gget/blob/94726ea828f3904e2d988b3de062140437fc1e32/taffish.toml) · Image: `ghcr.io/taffish/gget:0.30.9-r1`

<details>
<summary>Package overview</summary>

Query reference databases with the [gget CLI or Python package](https://scverse.org/gget/).
For offline work you can inspect commands, work with local files or verify an
authorized ELM snapshot. Most database queries still contact external services.

- TAFFISH tool: `gget` **0.30.9-r1** · command `taf-gget` · [repository](https://github.com/taffish/gget)
- Image: `ghcr.io/taffish/gget:0.30.9-r1` · `linux/amd64`
- Upstream: [scverse/gget v0.30.9](https://github.com/scverse/gget/releases/tag/v0.30.9)
  · [PyPI distribution](https://pypi.org/project/gget/0.30.9/)
- Packaging: Apache-2.0. Upstream: BSD-2-Clause. The database, connector
  and bundled tools have separate terms. See [License and citation](#license-and-citation).

</details>

<details>
<summary>Installation notes and alternatives</summary>

Refresh your local TAFFISH index
and install the exact release. Running gget requires an
[amd64 container backend](#backends-and-platform).

```sh
taf update
taf install gget 0.30.9-r1
taf-gget-v0.30.9-r1 --version
taf-gget-v0.30.9-r1 -- --version
```

The wrapper reports `0.30.9-r1` and the program inside the image reports
`0.30.9`. The examples below use `taf-gget`, which selects the latest
installed version. Use `taf-gget-v0.30.9-r1` to keep these commands pinned.

</details>

<details>
<summary>Backends and platform</summary>

### Backends and platform

To use Podman, select the backend before starting the command.

```sh
export TAFFISH_CONTAINER_BACKEND=podman
taf-gget -- --version
```

| Backend | Selection | Writable parent during import | Read-only snapshot during use |
| --- | --- | --- | --- |
| Docker | `TAFFISH_CONTAINER_BACKEND=docker` | `--volume=HOST:/resource-install` | `--volume=HOST/ID:/resources/gget/elm:ro` |
| Podman | `TAFFISH_CONTAINER_BACKEND=podman` | `--volume=HOST:/resource-install` | `--volume=HOST/ID:/resources/gget/elm:ro` |
| Apptainer | `TAFFISH_CONTAINER_BACKEND=apptainer` | `--bind=HOST:/resource-install` | `--bind=HOST/ID:/resources/gget/elm:ro` |

These arguments are generated by the app from the variables above, not
additional flags to pass after `taf-gget`. For Docker and Podman the app also
requests `--platform linux/amd64`. The four Linux executables supplied with
this distribution are x86-64. Docker and Podman on arm64 hosts would need
amd64 emulation. Use a native amd64 runner for the tested configuration.
No GUI, GPU, desktop server, notebook server or published port is required.
Matplotlib defaults to noninteractive Agg, with a writable cache in the
container's `/tmp`.

If discovery cannot be used, prefer `TAFFISH_GGET_ELM_DB_PATH`. To supply
the equivalent analysis mount yourself, first unset the installation variable
and disable automatic discovery. In an isolated shell with no conflicting run
arguments, set `snap` to the absolute snapshot directory and choose one:

```sh
snap=/approved/sample-1
unset TAFFISH_GGET_ELM_DB_INSTALL_ROOT
export TAFFISH_GGET_ELM_DB_AUTO_MOUNT=0
mount="$snap:/resources/gget/elm:ro"
setting=TAFFISH_GGET_ELM_ROOT=/resources/gget/elm
TAFFISH_CONTAINER_BACKEND=docker TAFFISH_DOCKER_RUN_ARGS="-v $mount --env $setting" taf-gget -- --version
TAFFISH_CONTAINER_BACKEND=podman TAFFISH_PODMAN_RUN_ARGS="-v $mount --env $setting" taf-gget -- --version
TAFFISH_CONTAINER_BACKEND=apptainer TAFFISH_APPTAINER_RUN_ARGS="--bind $mount --env $setting" taf-gget -- --version
```

Do not override site policy. Only use trusted paths. For imports, use the separate
installation variable to bind the parent. Never substitute a marker for a mount.
If a selection fails, check the snapshot ID, parent permissions and manifest;
disable selection to inspect unrelated modules.

</details>

<details>
<summary>Testing</summary>

On 17 December 2026 the package was tested on native Linux amd64. Each
direct check used a fresh offline container. Wrapper checks used the built
launcher and real host mounts as an ordinary user.

| Backend | Direct checks | Shared offline wrapper cases | Public queries |
| --- | --- | --- | --- |
| Docker | 28/28 writable root, 28/28 read-only root | 90/90 as expected | 9/9 |
| Podman | 28/28 writable root, 28/28 read-only root | 90/90 as expected | 2/2 with slirp4netns |
| Apptainer | 28/28 read-only SIF | 90/90 as expected | 2/2 with the host resolver mounted read-only |

The 90 cases per backend include 28 expected nonzero exits. They cover
dispatch, client imports, setup diagnostics, local files, ELM import and
read-only reuse. Docker also passed nine offline file, table and chart
checks. Only synthetic ELM data was used. The legacy text client sent
dummy requests to a loopback server. Live billing, authentication and
model availability remain unverified.

The first two public requests on each of Podman and Apptainer failed.
On this host the default rootless Podman network driver could not open
the private network namespace. The installed slirp4netns driver worked.
Suppressing site binds in Apptainer left the resolver file empty. Restoring
read-only access to the host resolver allowed both requests to finish.
These observations concern this runner. Check local policy before selecting
network or mount settings. Service availability and scientific accuracy
are outside these engineering checks.

</details>

## Troubleshooting

- If even the upstream help fails, unset the installation variable and set
  `TAFFISH_GGET_ELM_DB_AUTO_MOUNT=0`. Check the selected files before reuse.
- If an import reports a busy parent, wait for the other importer and
  repeat the dry run. Do not remove locks or replace an unverified directory.
- If a query times out, test the local version command separately and check
  service availability and access terms. Never attach private inputs to logs.
- For Bgee orthologs, run a separate lookup for each ID. Do not switch to
  expression mode to work around an ID error.

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: BSD-2-Clause; bundled helper binaries, AlphaFold support files, bundled Python client dependencies and MySQL Connector/Python retain their separate terms.

[Apache-2.0](LICENSE) applies to the TAFFISH packaging, not to all included
software. See the upstream BSD-2-Clause terms, bundled notices under
`/opt/gget/share/licenses/` and the installed distribution metadata.
[MySQL Connector/Python](https://dev.mysql.com/doc/dev/connector-python/latest/license.html)
has its own GPL terms and exceptions. Review applicable terms before reuse
or redistribution. The ELM license and each online provider's terms are
independent of the software licenses.

Cite Luebbert L, Pachter L. [Efficient querying of genomic reference databases
with gget](https://doi.org/10.1093/bioinformatics/btac836). Bioinformatics,
2023. Cite the underlying data sources and tools where applicable.

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
