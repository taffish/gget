gget 0.30.9-r1 - Query reference services or work with local files (linux/amd64)

Usage:
  taf-gget -- --help
  taf-gget gget MODULE [OPTIONS]
  taf-gget gget-elm-resources [OPTIONS]
  taf-gget python SCRIPT.py

Inspect commands offline:
  taf-gget -- --version
  taf-gget gget search --help
  taf-gget gget info --help

Look up public records (network required):
  taf-gget gget search ACTB --species human --limit 2 --quiet
  taf-gget gget info ENSG00000075624 --ncbi --uniprot --quiet
  taf-gget gget info ENSG00000075624 --ncbi --uniprot --csv --out actb.csv
  taf-gget gget bgee ENSG00000075624 --quiet
  taf-gget gget cbio search melanoma breast

cbio search prints sorted study IDs for types matching either lowercase
term. See stderr if the JSON list is empty. The clients are preinstalled.
setup may request upgrades. The legacy gpt client exposes keys in arguments.

Bgee takes one ID for orthologs. Use --type expression for expression
calls with one or more IDs from the same species.

Search can match partial text. For info, --ncbi and --uniprot
turn those services OFF. Both commands print JSON by default. Use --csv for
a table and --out for a new file. Check results before reusing them.

Align a local file:
  taf-gget gget muscle sequences.fa -o aligned.afa

Use "gget" before the module name. Bare "taf-gget search" tries to run a
program called search. Use -- for upstream options.
Most queries send data to external services. Check access and terms first.
Use files under the current directory and choose fresh output names.
For muscle, use a multi-record FASTA with a dot in its path (e.g. input.fa).
Use -o for aligned FASTA. Omit it for a colored terminal view.
Use -q to reduce gget messages. MUSCLE itself may still print progress.

Local ELM data:
  Obtain permission and the four official files first (see README).
  Put only these files in ./elm-source. Do not redistribute them:
    elms_classes.tsv, elm_instances.fasta, elm_instances.tsv,
    elm_interaction_domains.tsv
  Choose a snapshot ID and create a private installation directory:

  db="$HOME/.local/share/taffish/databases/gget/elm"
  mkdir -p -m 700 "$db"
  export TAFFISH_GGET_ELM_DB_INSTALL_ROOT="$db"
  taf-gget gget-elm-resources --snapshot-id sample-1 --source-dir ./elm-source --dry-run

  After accepting the terms, run ONE of:
  TAFFISH_CONTAINER_BACKEND=docker taf-gget gget-elm-resources \
    --snapshot-id sample-1 --source-dir ./elm-source --license-accepted
  TAFFISH_CONTAINER_BACKEND=podman taf-gget gget-elm-resources \
    --snapshot-id sample-1 --source-dir ./elm-source --license-accepted
  TAFFISH_CONTAINER_BACKEND=apptainer taf-gget gget-elm-resources \
    --snapshot-id sample-1 --source-dir ./elm-source --license-accepted
  unset TAFFISH_GGET_ELM_DB_INSTALL_ROOT

  On Docker, Podman or Apptainer, select and check the read-only copy:
  export TAFFISH_GGET_ELM_DB_SNAPSHOT=sample-1
  taf-gget gget-elm-resources --verify-only --resource-root /resources/gget/elm \
    --snapshot-id sample-1
  taf-gget gget elm --help
  taf-gget gget elm MKTAYIAKQRQISFVKSHFSRQDILDLWIYHTQGYFP --quiet --out "pair json"
  Replace the example with one inline protein string. Use a new directory:
  existing result files can be replaced. Omit --out for two JSON arrays.
  unset TAFFISH_GGET_ELM_DB_SNAPSHOT

  TAFFISH_GGET_ELM_DB_PATH=/approved/sample-1 overrides snapshot lookup.
  TAFFISH_GGET_ELM_DB_AUTO_MOUNT=0 disables selection. Use an absolute
  host directory without whitespace, colons, commas or glob characters.
  A missing or invalid selection can prevent even gget --help from running.
  Local data does not make every query offline.

More help:
  taf-gget gget MODULE --help
  taf-gget gget-elm-resources --help
  https://github.com/taffish/gget

Wrapper options:
  taf-gget --help       Show this TAFFISH help.
  taf-gget --version    Show the wrapper version.
  taf-gget --compile    Print the generated wrapper shell.
  taf-gget -- --help    Show upstream help.
