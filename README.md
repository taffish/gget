# gget

`gget` packages the scverse `gget` command-line tool and Python package for TAFFISH.

Package identity:

- name: `gget`
- command: `taf-gget`
- kind: `tool`
- version: `0.30.8-r1`
- license: Apache-2.0 for TAFFISH packaging
- upstream: `scverse/gget` `v0.30.8`
- upstream license: BSD-2-Clause, plus bundled helper binary notices
- image: `ghcr.io/taffish/gget:0.30.8-r1`
- native platform: `linux/amd64`

## What This App Packages

`gget` is a command-line and Python toolkit for querying genomic reference
databases. The upstream CLI includes modules such as `ref`, `search`, `info`,
`seq`, `blast`, `blat`, `muscle`, `diamond`, `enrichr`, `archs4`, `pdb`,
`virus`, `elm`, `cellxgene`, `cosmic`, `mutate`, `opentargets`, `cbio`,
`bgee`, `g2p`, and `8cube`.

This TAFFISH app installs upstream `gget==0.30.8` from the PyPI wheel, verifies
the PyPI source distribution checksum for metadata and license capture, and
keeps the upstream Linux helper binaries used by modules such as `muscle`,
`diamond`, `alphafold`, and `virus`.

## Scope

This app supports:

- the upstream `gget` CLI as the default command;
- Python package use through command mode, for example `taf-gget python -c 'import gget'`;
- upstream modules that use remote APIs, when the selected container backend has network access;
- local/offline modules such as `mutate`, plus bundled Linux helper binaries for `muscle` and `diamond`;
- upstream `setup` commands as explicit user actions.

This app does not bundle:

- external production databases from Ensembl, UniProt, NCBI, BLAST, Enrichr,
  OpenTargets, cBioPortal, COSMIC, CELLxGENE, ELM, AlphaFold, or similar services;
- the optional `gget[cellxgene]` extra by default, because it is a much heavier
  optional runtime and upstream itself keeps it separate;
- OpenAI API credentials or commercial/licensed third-party data.

## Container Contents

- `gget`: upstream command-line interface.
- `python` / `python3`: Python 3.12 runtime with `gget` and core dependencies.
- `curl` and `git`: kept because upstream setup/download paths and several modules invoke them.
- bundled upstream helper binaries under the installed `gget/bins/Linux/` path:
  `diamond`, `muscle`, `jackhmmer`, and `datasets`.

The upstream wheel also contains macOS and Windows helper binaries. They are
removed from this Linux image after installation; the Linux helper binaries and
their license notices are retained.

## Usage

Default upstream command:

```sh
taf-gget -- --help
taf-gget -- --version
taf-gget -- ref homo_sapiens
taf-gget -- search -s homo_sapiens ace2
taf-gget -- info ENSG00000130234
taf-gget -- seq --translate ENSG00000130234
```

Run an explicit packaged command through TAFFISH command mode:

```sh
taf-gget gget --version
taf-gget gget mutate seq.fa -m mutations.csv -k 20 -o mutated.fa
taf-gget python -c 'import gget; print(gget.__version__)'
```

For upstream subcommands, prefer `taf-gget gget <module> ...` or
`taf-gget -- <module> ...`. A bare `taf-gget search ...` is interpreted by
TAFFISH command mode as a request to run an executable named `search` inside
the container, not as `gget search`.

## Inputs and Outputs

Most `gget` modules accept gene symbols, Ensembl IDs, accession IDs, sequences,
or simple text terms and return tables, JSON, FASTA, PDB, AnnData, alignments,
or downloaded files depending on the module.

Examples:

```sh
taf-gget -- ref homo_sapiens
taf-gget -- enrichr -db ontology ACE2 AGT AGTR1
taf-gget -- muscle sequences.fa -o aligned.afa
taf-gget -- diamond query.fa -ref reference.fa -o diamond-out
taf-gget -- mutate seq.fa -m mutations.csv -k 20 -o mutated.fa
```

Module-specific options are best discovered with upstream help:

```sh
taf-gget -- <module> --help
taf-gget gget <module> --help
```

For `mutate`, pass `-k/--k` explicitly in reproducible runs. Upstream documents
`None` as the default flank behavior, but an explicit value avoids ambiguity in
minimal command-line examples.

## Resources, Databases, and Platform

`gget` is primarily an online database-query tool. Most scientific modules need
network access at runtime and rely on the availability, versioning, rate limits,
and licenses of upstream web services. TAFFISH smoke tests therefore do not run
live Ensembl, NCBI, BLAST, Enrichr, OpenTargets, CELLxGENE, COSMIC, cBioPortal,
or AlphaFold queries.

The upstream PyPI wheel bundles Linux x86-64 helper binaries. This image is
therefore declared as native `linux/amd64` only. On Apple Silicon or other
arm64 hosts, Docker/Podman can still run it through amd64 emulation; the app
embeds `--platform linux/amd64` for Docker and Podman in `src/main.taf`.
Apptainer behavior on non-amd64 hosts depends on local compatibility support.

`gget setup elm`, `gget setup cellxgene`, `gget setup alphafold`, `gget setup gpt`,
and `gget setup cbio` may download data or install additional Python packages.
In normal TAFFISH container runs these changes happen inside the temporary
container filesystem and are not a persistent package update. For reproducible
pipelines, prefer documenting the exact setup command in the workflow or create
a dedicated derivative image when a heavy optional setup is required.

## Boundaries

- Core package dependencies are installed; the optional `cellxgene` extra is not.
- Remote API modules require network access and may change with upstream service
  schemas, authentication, rate limits, and database releases.
- The `gpt` module requires a user-provided API key and the optional OpenAI
  package setup; it is not exercised by TAFFISH smoke.
- AlphaFold support in upstream `gget` is marked by upstream as no longer
  actively maintained; this image keeps the packaged support files but does not
  turn `gget` into a full AlphaFold runtime.
- COSMIC and other licensed resources may require user credentials or acceptance
  of third-party terms.

## Testing

The smoke test covers:

- `gget --version` and top-level/module help;
- Python import of `gget` and core dependencies;
- local `gget muscle` alignment using the bundled Linux MUSCLE binary;
- local `gget diamond` alignment using the bundled Linux DIAMOND binary;
- `gget mutate --help`, while full mutation output behavior is left to user
  datasets rather than overfitting a tiny smoke example;
- direct execution probes for bundled Linux helper binaries.

The smoke test is intentionally offline and does not replace full validation of
live remote database queries on production datasets.

## License and Citation

TAFFISH app packaging is Apache-2.0.

Upstream `gget` is BSD-2-Clause. Bundled helper binaries and AlphaFold support
files keep their upstream notices inside the image under
`/opt/gget/share/licenses/`.

If you use `gget`, cite:

Luebbert L, Pachter L. Efficient querying of genomic reference databases with
gget. Bioinformatics. 2023. https://doi.org/10.1093/bioinformatics/btac836

Upstream documentation:

- https://github.com/scverse/gget
- https://pachterlab.github.io/gget
