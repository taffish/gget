# gget

`gget` packages the scverse genomic-database CLI and Python package for TAFFISH.

Package identity:

- name: `gget`
- command: `taf-gget`
- kind: `tool`
- version: `0.30.8-r2`
- TAFFISH packaging license: Apache-2.0
- upstream: [`scverse/gget` `v0.30.8`](https://github.com/scverse/gget/releases/tag/v0.30.8)
- upstream license: BSD-2-Clause, plus bundled helper notices
- image: `ghcr.io/taffish/gget:0.30.8-r2`
- native platform: `linux/amd64`

## What This App Packages

The image installs the pinned `gget==0.30.8` PyPI wheel and records the
checksummed wheel and source distribution. It exposes the upstream `gget` CLI,
Python 3.12, and the Linux `diamond`, `muscle`, `jackhmmer`, and NCBI `datasets`
binaries shipped by upstream. Non-Linux bundled binaries are removed.

Release 2 is a same-upstream backend repair. Upstream calls `chmod` on several
already-executable bundled helpers. That write fails on an Apptainer read-only
SIF. The candidate keeps upstream behavior for genuinely non-executable files,
but skips the write when the execute bit is already present. It applies this
bounded repair to MUSCLE, NCBI datasets, and jackhmmer.

## Scope

This app supports:

- all core upstream CLI modules and Python imports;
- online API/database modules when runtime network access and upstream terms permit;
- offline `muscle`, `diamond`, `mutate`, and packaged-helper execution;
- a read-only, checksummed local ELM database snapshot prepared from files the
  user has lawfully acquired.

This app does not bundle or silently acquire:

- production databases, API credentials, or licensed service content;
- the optional `gget[cellxgene]` dependency set;
- a maintained AlphaFold runtime or AlphaFold parameters;
- ELM data or acceptance of the ELM license on the user's behalf.

## Usage and Command Mode

The default command is upstream `gget`:

```sh
taf-gget -- --help
taf-gget -- --version
taf-gget gget ref homo_sapiens
taf-gget gget search -s homo_sapiens ace2
taf-gget gget muscle sequences.fa -o aligned.afa
```

TAFFISH automatic command mode exposes packaged executables:

```sh
taf-gget gget info ENSG00000130234
taf-gget python -c 'import gget; print(gget.__version__)'
taf-gget gget-elm-resources --help
```

Use `taf-gget gget <gget-module> ...`. Bare `taf-gget search ...` and
`taf-gget -- search ...` ask command mode to execute a binary named `search`;
they do not select the `gget search` module. Reserve `--` for option-leading
arguments such as `taf-gget -- --help`.

## Inputs and Outputs

Depending on the module, inputs are gene symbols, Ensembl/UniProt accessions,
species names, text queries, nucleotide or protein sequences, FASTA, and
module-specific CSV/TSV files. Outputs include terminal tables, JSON, FASTA,
PDB, AnnData, alignments, downloaded reference files, or a module-specific
output directory. Use `taf-gget gget <module> --help` for the authoritative
module interface.

For reproducible `mutate` runs, pass `-k/--k` explicitly. For file-producing
commands, choose an output path in the current mounted work directory.

## ELM Resource Contract

ELM is the one reusable local database in the core gget interface. The unit of
reuse is one explicitly named snapshot containing exactly these upstream files:

- `elm_instances.fasta`
- `elms_classes.tsv`
- `elm_instances.tsv`
- `elm_interaction_domains.tsv`

The [ELM academic license](http://elm.eu.org/media/Elm_academic_license.pdf)
requires prior acceptance and restricts use and copying. The app therefore has
no ELM downloader. The user must accept the official terms, obtain the files,
and decide whether personal or institution-local sharing is allowed. Do not
redistribute a prepared snapshot through this app or image.

Prepare a personal snapshot from a source directory below the current working
directory:

```sh
mkdir -p "$HOME/.local/share/taffish/databases/gget/elm"
cd /path/containing/elm-source
TAFFISH_GGET_ELM_DB_INSTALL_ROOT="$HOME/.local/share/taffish/databases/gget/elm" \
  taf-gget gget-elm-resources \
  --snapshot-id 2026-08-31 --source-dir "$PWD/elm-source" --license-accepted
```

The helper never downloads. It validates the exact four-member source, computes
SHA-256 identities, writes a JSON manifest plus TSV inventory and ready marker,
uses a per-snapshot lock and staging directory, atomically promotes the prepared
snapshot, and makes it read-only reusable by ordinary users. A complete existing
snapshot is verified and reused; `--force` explicitly replaces it. Use
`--dry-run` before import and `--verify-only --resource-root PATH` for deep
verification. `--quick` skips member re-hashing and is only a structural check.

Standard discovery searches, in order:

1. `~/.local/share/taffish/databases/gget/elm/<snapshot>`
2. `/usr/local/share/taffish/databases/gget/elm/<snapshot>`
3. `/opt/taffish/databases/gget/elm/<snapshot>`

Select or override a prepared snapshot:

```sh
TAFFISH_GGET_ELM_DB_SNAPSHOT=2026-08-31 taf-gget gget elm PROTEIN_SEQUENCE -o elm-out
TAFFISH_GGET_ELM_DB_PATH=/approved/path/2026-08-31 taf-gget gget elm PROTEIN_SEQUENCE -o elm-out
TAFFISH_GGET_ELM_DB_AUTO_MOUNT=0 taf-gget -- --help
```

The wrapper refuses missing, incomplete, incompatible, or unsafe-path resource
roots. A selected snapshot is mounted read-only at `/resources/gget/elm` and
gget reads it through `TAFFISH_GGET_ELM_ROOT`. Manual backend fallback is an
equivalent read-only bind plus that container environment variable.

For a site install, an administrator may prepare a snapshot under
`/usr/local/share/taffish/databases/gget/elm` or `/opt/taffish/...`, then grant
ordinary users read-only traversal, only where the institution's accepted ELM
terms and copy limit permit that use. The helper does not broaden those terms.

## Other Resource Classes

Most gget modules are live network queries, not versioned local databases.
`ref`, `virus`, and cBioPortal paths produce project-specific downloads or
outputs and should be placed in the mounted work directory. `setup cellxgene`,
`setup gpt`, and `setup cbio` install optional Python packages; use a pinned
derivative image when persistence is required rather than treating them as data
mounts. Upstream marks its AlphaFold support as no longer maintained, and this
image lacks the full AlphaFold/OpenMM runtime and multi-gigabyte parameter set;
that path requires a separately validated derivative image.

## Backend Usage and Capability Matrix

| Capability | Docker | Podman | Apptainer | Boundary |
| --- | --- | --- | --- | --- |
| Core CLI and offline smoke | `TAFFISH_CONTAINER_BACKEND=docker taf-gget -- --version` | `TAFFISH_CONTAINER_BACKEND=podman taf-gget -- --version` | `TAFFISH_CONTAINER_BACKEND=apptainer taf-gget -- --version` | Native `linux/amd64`; Docker/Podman platform selection is encoded by the app. |
| ELM prepare bind | Set backend and `TAFFISH_GGET_ELM_DB_INSTALL_ROOT`, then run `taf-gget gget-elm-resources ...` | Same | Same | The wrapper creates an actual writable `/resource-install` bind; a marker alone is rejected. |
| ELM analysis bind | Set backend and `TAFFISH_GGET_ELM_DB_SNAPSHOT` or `..._PATH`, then run `taf-gget gget elm ...` | Same | Same | Prepared snapshot is bound read-only and verified before launch. |
| Online modules | Available when the Docker run has network | Available when the Podman run has network | Available when site Apptainer networking permits | Remote service identity, availability, credentials, and terms remain external. |

On arm64 hosts, Docker and Podman use amd64 emulation; that is not native arm64
support. Apptainer requires an amd64 host or site-provided compatible execution.

## Troubleshooting

- `requested ELM snapshot was not found`: install it under a standard root or
  set `TAFFISH_GGET_ELM_DB_PATH` to the prepared snapshot directory.
- `ELM database root is incomplete or incompatible`: run the helper's deep
  `--verify-only`; do not edit a prepared snapshot in place.
- `/resource-install requires an actual wrapper bind`: set the host-side
  `TAFFISH_GGET_ELM_DB_INSTALL_ROOT`; do not inject the marker manually.
- remote module failure under `--network none`: that module is online by design;
  offline smoke covers only local functionality.
- `cellxgene`, GPT, cBio setup, or AlphaFold dependencies are missing: create
  and validate an explicit derivative image for that optional runtime.

## Testing

The release smoke set contains 14 executable-existence checks and 10 exact test
commands. It covers version/help, Python imports, local MUSCLE and DIAMOND work,
all bundled helper binaries, NCBI datasets identity, ELM no-download/license
guards, ELM import/deep verification/real analysis/corruption rejection, and
the read-only helper-source contract. Live service queries and production ELM
content are intentionally outside smoke.

Release validation separately runs every manifest command in a fresh disconnected
container, then in a read-only-root non-root proxy with only `/tmp` and the work
directory writable; it also uses a real read-only SIF and real wrapper binds for
Docker, Podman, and Apptainer. Exact candidate receipts belong to the release
handoff; these checks do not establish scientific validity for arbitrary remote
database results.

## License and Citation

TAFFISH app packaging is Apache-2.0. Upstream gget is BSD-2-Clause. Bundled
helper and AlphaFold support notices are retained under `/opt/gget/share/licenses/`.
ELM data has separate terms and is never included in the image.

If you use gget, cite Luebbert L, Pachter L. *Efficient querying of genomic
reference databases with gget*. Bioinformatics. 2023.
<https://doi.org/10.1093/bioinformatics/btac836>.

Upstream documentation: <https://pachterlab.github.io/gget>.
