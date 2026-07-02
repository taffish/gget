gget 0.30.8-r1

Purpose:
  Package the scverse gget command-line tool and Python package for querying
  genomic reference databases.

Usage:
  taf-gget -- --help
  taf-gget -- --version
  taf-gget -- ref homo_sapiens
  taf-gget -- search -s homo_sapiens ace2
  taf-gget python -c 'import gget; print(gget.__version__)'

Common workflows:
  taf-gget -- ref homo_sapiens
  taf-gget -- search -s homo_sapiens ace2
  taf-gget -- info ENSG00000130234
  taf-gget -- seq --translate ENSG00000130234
  taf-gget -- muscle sequences.fa -o aligned.afa
  taf-gget -- diamond query.fa -ref reference.fa -o diamond-out
  taf-gget -- mutate seq.fa -m mutations.csv -k 20 -o mutated.fa

Packaged commands:
  gget       Upstream CLI with modules for reference/database querying.
  python     Python 3.12 runtime with gget and core dependencies.
  curl/git   Used by upstream setup/download paths.

Important command-mode note:
  gget modules such as search, info, seq, muscle, and diamond are subcommands
  of the upstream gget executable.

  Use:
    taf-gget -- search -s homo_sapiens ace2
    taf-gget gget search -s homo_sapiens ace2
  Avoid bare "taf-gget search ..."; that asks command mode to run an executable
  named search inside the container.

Upstream help and version:
  taf-gget -- --help
  taf-gget -- --version
  taf-gget -- <module> --help
  taf-gget gget <module> --help

Common modules:
  ref, search, info, seq, blast, blat, muscle, diamond, enrichr, archs4, pdb,
  virus, elm, cellxgene, cosmic, mutate, opentargets, cbio, bgee, g2p, 8cube,
  setup.

Inputs:
  Gene symbols, Ensembl IDs, accession IDs, species names, sequences, FASTA
  files, mutation CSV/TSV files, or module-specific query terms.

Key outputs:
  Tables, JSON, FASTA, PDB, AnnData, alignments, downloaded data files, or
  module-specific reports depending on the selected gget module.

Platform and resources:
  This image is native linux/amd64 only because upstream gget bundles Linux
  x86-64 helper binaries. Docker and Podman embed --platform linux/amd64.

  Most modules query Ensembl, UniProt, NCBI, BLAST, Enrichr, OpenTargets,
  CELLxGENE, COSMIC, cBioPortal, Bgee, and AlphaFold-related resources.
  Live queries require network access and upstream terms.

Boundaries:
  The optional gget[cellxgene] extra is not bundled by default.
  gget setup commands may download data or install optional packages inside
  the temporary container filesystem; treat them as explicit, non-smoke setup.
  COSMIC, GPT/OpenAI, and other third-party services may require user keys or
  separate license terms.
  For mutate, pass -k explicitly in scripted runs to avoid default-flank
  ambiguity in small command-line examples.
  TAFFISH smoke is offline and covers local package import, module help,
  muscle, diamond, version, and bundled helper binary availability.

Detailed documentation:
  https://github.com/scverse/gget
  https://pachterlab.github.io/gget

Wrapper options:
  taf-gget --help       Show this TAFFISH help.
  taf-gget --version    Show TAFFISH wrapper version.
  taf-gget --compile    Compile the TAFFISH wrapper.
  taf-gget -- --help    Pass option-leading arguments to the default command.

Citation:
  Luebbert L, Pachter L. Efficient querying of genomic reference databases
  with gget. Bioinformatics. 2023. doi:10.1093/bioinformatics/btac836
