gget 0.30.8-r2

Usage:
  taf-gget -- --help
  taf-gget -- --version
  taf-gget gget ref homo_sapiens
  taf-gget gget search -s homo_sapiens ace2
  taf-gget gget muscle sequences.fa -o aligned.afa
  taf-gget gget diamond query.fa -ref reference.fa -o diamond-out

Choose a module:
  Use "taf-gget gget <module> ...". Bare "taf-gget search ..." and
  "taf-gget -- search ..." look for an executable named search.
  Reserve -- for option-leading arguments such as "taf-gget -- --help".
  Show module options with: taf-gget gget <module> --help

Packaged commands:
  taf-gget gget --version
  taf-gget python -c 'import gget; print(gget.__version__)'
  taf-gget gget-elm-resources --help

Inputs and outputs:
  Modules accept identifiers, species, text queries, sequences, FASTA, or
  module-specific CSV/TSV. Outputs include tables, JSON, FASTA, PDB, AnnData,
  alignments, downloads, or output directories. Put file outputs in the
  current work directory. Pass mutate -k explicitly in scripted runs.

Network boundary:
  Most database/API modules require runtime network access and upstream terms.
  Offline paths include local muscle, diamond, mutate, and prepared ELM data.
  TAFFISH smoke does not query live services.

Prepare ELM data:
  First accept the official ELM terms and lawfully obtain these four files:
    elm_instances.fasta
    elms_classes.tsv
    elm_instances.tsv
    elm_interaction_domains.tsv

  Put them in ./elm-source, choose a snapshot ID, then run one backend:

  Docker:
    TAFFISH_CONTAINER_BACKEND=docker \
    TAFFISH_GGET_ELM_DB_INSTALL_ROOT="$HOME/.local/share/taffish/databases/gget/elm" \
      taf-gget gget-elm-resources --snapshot-id 2026-08-31 \
      --source-dir "$PWD/elm-source" --license-accepted

  Podman:
    TAFFISH_CONTAINER_BACKEND=podman \
    TAFFISH_GGET_ELM_DB_INSTALL_ROOT="$HOME/.local/share/taffish/databases/gget/elm" \
      taf-gget gget-elm-resources --snapshot-id 2026-08-31 \
      --source-dir "$PWD/elm-source" --license-accepted

  Apptainer:
    TAFFISH_CONTAINER_BACKEND=apptainer \
    TAFFISH_GGET_ELM_DB_INSTALL_ROOT="$HOME/.local/share/taffish/databases/gget/elm" \
      taf-gget gget-elm-resources --snapshot-id 2026-08-31 \
      --source-dir "$PWD/elm-source" --license-accepted

  The helper never downloads ELM data. Use --dry-run before import. Verify a
  prepared snapshot with --verify-only --resource-root PATH. Site-wide roots
  are supported only when the administrator's accepted license permits sharing.

Use ELM data:
  Docker:
    TAFFISH_CONTAINER_BACKEND=docker TAFFISH_GGET_ELM_DB_SNAPSHOT=2026-08-31 \
      taf-gget gget elm PROTEIN_SEQUENCE -o elm-out
  Podman:
    TAFFISH_CONTAINER_BACKEND=podman TAFFISH_GGET_ELM_DB_SNAPSHOT=2026-08-31 \
      taf-gget gget elm PROTEIN_SEQUENCE -o elm-out
  Apptainer:
    TAFFISH_CONTAINER_BACKEND=apptainer TAFFISH_GGET_ELM_DB_SNAPSHOT=2026-08-31 \
      taf-gget gget elm PROTEIN_SEQUENCE -o elm-out

  Override discovery with TAFFISH_GGET_ELM_DB_PATH=/prepared/snapshot.
  Disable automatic ELM mounting with TAFFISH_GGET_ELM_DB_AUTO_MOUNT=0.
  Missing, incomplete, incompatible, or unsafe paths fail before gget starts.

Platform and optional runtimes:
  Native support is linux/amd64. Docker/Podman on arm64 use encoded amd64
  emulation; Apptainer needs compatible amd64 execution. The optional
  cellxgene extra, GPT/cBio setup packages, full AlphaFold runtime, and
  AlphaFold parameters are not bundled; use a separately validated image.

More help:
  https://pachterlab.github.io/gget
  https://github.com/taffish/gget
Wrapper options:
  taf-gget --compile    Compile the wrapper.
  taf-gget -- --help    Pass option-leading arguments to upstream gget.
