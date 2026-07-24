occultercut 1.1-r1

Genome GC-composition segmentation and AT-rich region analysis.

USAGE
  taf-occultercut -- -h
  taf-occultercut -- -f GENOME.fa [OPTIONS]
  taf-occultercut OcculterCut -f GENOME.fa [OPTIONS]
  taf-occultercut occultercut-mito-filter [--db PREFIX] GENOME.fa GENES.gff3

OCCULTERCUT OPTIONS
  -f FILE       Genome assembly in FASTA format; required
  -a FILE       Optional gene annotation in GFF3 format
  -i VALUES     Manual comma-separated GC cutoffs, for example 40 or 30,50,70
  -h            Show upstream help and runtime identity

QUICK START
  mkdir occultercut-out
  cd occultercut-out
  taf-occultercut -- -f ../genome.fa -a ../genes.gff3 -i 40

  Omit -i to let OcculterCut attempt automatic two-distribution fitting.
  OcculterCut has no dedicated --version option; OcculterCut -h starts with
  "OcculterCut v 1.1".

INPUT CONTRACT
  FASTA scaffold IDs are read from the text after ">" through the first space.
  They must exactly match GFF3 column 1.
  Coding exons must use feature type CDS. Records for one gene or transcript
  must share a Parent ID. Upstream does not validate malformed FASTA or GFF3
  before analysis.

OUTPUTS
  OcculterCut writes fixed names in the current directory and may overwrite
  existing files. Always run it in a fresh output directory.
  Every run writes:
    compositionGC.txt   Genome fraction in one-percent GC intervals
    regions.gff3        Compositionally segmented regions
    myGenome.txt        Assembly and grouping summary

  Grouped runs also write groupedRegions.gff3, groupedGenes.gff3,
  distances.txt, and nuc_frequencies.R*. Gene-aware output requires -a.
  Automatic fitting can also write plot.plt.

MITOCHONDRIAL FILTER
  The helper identifies scaffolds with nucleotide identity above 75% and
  aggregate query coverage of at least 50% against a mitochondrial BLAST DB.
  mkdir mito-filter-out
  cd mito-filter-out
  taf-occultercut occultercut-mito-filter ../genome.fa ../genes.gff3

  It writes genome.fasta, mito.fasta, and annotation_noMito.gff3 and uses fixed
  temporary names. Existing files with those names are overwritten.
DATABASE
  A small historical fungal mitochondrial database from the upstream archive
  is embedded at /opt/occultercut/share/mito-db/MITO_DB.
  For production work, build a current project-local database:
  taf-occultercut makeblastdb \
    -dbtype nucl -in fungal_mitochondria.fa -out mito-db/MITO_DB
  taf-occultercut occultercut-mito-filter \
    --db mito-db/MITO_DB genome.fa genes.gff3

  --db takes a BLAST database prefix, not a directory or FASTA filename.
  OCCULTERCUT_MITO_DB provides the same override.
PLOTTING
  gnuplot is included for the upstream plotting path:
  taf-occultercut gnuplot -e \
    "set terminal pngcairo; set output 'compositionGC.png'; \
     plot 'compositionGC.txt' with boxes"
  taf-occultercut gnuplot plot.plt

PLATFORM AND BOUNDARIES
  Native platforms: linux/amd64 and linux/arm64.
  Normal analysis and smoke tests are offline.
  The bundled mitochondrial database is historical, not automatically updated.
  AT-rich output is a compositional result, not proof of an evolutionary cause.

DOCUMENTATION
  Upstream manual in image:
    /opt/occultercut/share/doc/occultercut/instructions.pdf
  Project:
    https://sourceforge.net/projects/occultercut/
  Paper:
    https://doi.org/10.1093/gbe/evw121

TAFFISH WRAPPER
  taf-occultercut --help      Show this app help
  taf-occultercut --version   Show app version 1.1-r1
  taf-occultercut --compile   Print generated shell code
  taf-occultercut -- ARGS     Pass option-leading ARGS to OcculterCut
