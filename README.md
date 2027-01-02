# OcculterCut

OcculterCut divides genome assemblies into regions by GC content and identifies AT-rich segments.

OcculterCut is developed by the [OcculterCut project](https://sourceforge.net/projects/occultercut/). [TAFFISH](https://taffish.com) maintains this package and its container images.

> If you find TAFFISH useful in your research, please [cite our paper](https://doi.org/10.1093/bioinformatics/btag825).

**TAFFISH Tool** · `occultercut` · `1.1-r1`

📖 **Documentation** — Find installation instructions and package help on [TAFFISH Hub](https://taffish.github.io/en/apps/occultercut/1.1-r1/).\
📦 **Container images** — Available on [Docker Hub](https://hub.docker.com/r/taffish/occultercut) and [GHCR](https://github.com/taffish/occultercut/pkgs/container/occultercut).

**[Installation](#installation) · [Data and Databases](#data-and-databases) · [Quick Start](#quick-start) · [Usage](#usage) · [Inputs and Outputs](#inputs-and-outputs) · [Technical Details](#technical-details) · [Citation](#license-and-citation)**

## What's Included

OcculterCut 1.1 defaults to `OcculterCut` for GC segmentation and AT-rich region reports. Select `occultercut-mito-filter` or its alias `mito_filter.sh` for mitochondrial scaffold filtering. The bundled fungal mitochondrial database is a historical snapshot. The helper overwrites fixed filenames, so use a new directory.

## Installation

New to TAFFISH? [Install TAFFISH](https://github.com/taffish/taffish-docs/blob/main/en/quick-start.en.md#install-taffish) and prepare a supported container backend first.

Container platforms: `linux/amd64`, `linux/arm64`.

```sh
taf update
taf install occultercut 1.1-r1
```

## Data and Databases

### Resources, Databases, and Platform

The main analysis is CPU-only and does not need network access. Memory and
runtime increase with assembly size and segmentation complexity.

The image supports native `linux/amd64` and `linux/arm64`. Both architectures
compile OcculterCut from the same checksum-pinned source and use Debian's
native BLAST, bedtools, and gnuplot packages.

## Quick Start

Copy `genome.fa` and `genes.gff3` with matching scaffold IDs into a fresh directory because fixed output names can be overwritten.

```sh
taf-occultercut-v1.1-r1 OcculterCut -f genome.fa -a genes.gff3 -i 40
```

Read the summary in `myGenome.txt` and inspect the segments in `regions.gff3`.

## Usage

Access upstream help:

```sh
taf-occultercut -- -h
```

Run OcculterCut with an explicit GC cutoff:

```sh
mkdir occultercut-out
cd occultercut-out
taf-occultercut -- -f ../genome.fa -a ../genes.gff3 -i 40
```

The explicit command form is also available:

```sh
taf-occultercut OcculterCut -f genome.fa -a genes.gff3 -i 40
```

Omit `-i` to let OcculterCut attempt its two-Cauchy-distribution fit:

```sh
taf-occultercut -- -f genome.fa -a genes.gff3
```

### Command Mode

Automatic command mode exposes the packaged helpers and dependencies. Use
`taf-occultercut COMMAND ...` for commands whose name is not option-leading.
Use `taf-occultercut -- ...` when passing `-f`, `-a`, `-i`, or `-h` directly
to the default `OcculterCut` command.

OcculterCut does not implement a dedicated `--version` option. Runtime identity
is reported on the first line of `OcculterCut -h`.

### Mitochondrial Filtering

Mitochondrial scaffolds often have lower GC content and can be mistaken for
AT-rich nuclear compartments. The bundled helper reproduces the upstream
preprocessing rule: nucleotide identity must exceed 75%, and combined BLAST
hit coverage must cover at least 50% of a scaffold.

Run it in a fresh directory because it overwrites `genome.fasta`,
`mito.fasta`, `annotation_noMito.gff3`, and temporary filenames:

```sh
mkdir mito-filter-out
cd mito-filter-out
taf-occultercut occultercut-mito-filter ../genome.fa ../genes.gff3
```

The bundled database is small and works out of the box, but it is historical.
The helper script dates it to 2014-02-04, while the upstream PDF says
2015-02-04. For production work, prepare a current mitochondrial FASTA and
build a local BLAST database:

```sh
mkdir -p mito-db
taf-occultercut makeblastdb \
  -dbtype nucl -in fungal_mitochondria.fa -out mito-db/MITO_DB
taf-occultercut occultercut-mito-filter \
  --db mito-db/MITO_DB genome.fa genes.gff3
```

`--db` accepts a BLAST database prefix, not a directory. The equivalent
environment variable is `OCCULTERCUT_MITO_DB`. A project-local database can
live under the current mounted directory; a shared database can be mounted
with backend run arguments and passed through the same `--db` interface.

### TAFFISH help

```sh
taf-occultercut-v1.1-r1 --help
```

See [this release on TAFFISH Hub](https://taffish.github.io/en/apps/occultercut/1.1-r1/) for the original help and, where available, structured guides, parameters and command previews.

## Inputs and Outputs

### Inputs

| Input | Meaning | Notes |
| --- | --- | --- |
| FASTA | Genome assembly | Header ID is text after `>` through the first space |
| GFF3 | Optional gene annotation | Coding exons must use type `CDS` |
| `-i` values | Optional GC boundaries | Comma-separated percentages such as `40` or `30,50,70` |

FASTA scaffold IDs must exactly match GFF3 column 1. CDS records belonging to
one gene or transcript must share a `Parent` ID. Upstream does not validate
these contracts before analysis; malformed input can fail or yield misleading
output.

### Output Notes

OcculterCut writes fixed filenames in the current working directory and can
overwrite existing files. Run it in a fresh dedicated output directory.

Every analysis writes:

- `compositionGC.txt`: fraction of the genome by one-percent GC intervals
- `regions.gff3`: compositionally segmented regions
- `myGenome.txt`: assembly and grouping summary

When grouping succeeds or `-i` is supplied, it also writes
`groupedRegions.gff3`, `groupedGenes.gff3`, `distances.txt`, and
`nuc_frequencies.R*`. `groupedGenes.gff3` and meaningful gene-distance output
require `-a`.

Automatic fitting can additionally write `plot.plt`. Render the composition
table or fit with the packaged gnuplot:

```sh
taf-occultercut gnuplot -e \
  "set terminal pngcairo; set output 'compositionGC.png'; plot 'compositionGC.txt' with boxes"
taf-occultercut gnuplot plot.plt
```

## Technical Details

Release: [v1.1-r1](https://github.com/taffish/occultercut/tree/v1.1-r1) · [Package manifest](https://github.com/taffish/occultercut/blob/28bc0ec99e172288c9129c5de82493d4029230a5/taffish.toml) · Image: `ghcr.io/taffish/occultercut:1.1-r1`

<details>
<summary>Package overview</summary>

`occultercut` packages OcculterCut for TAFFISH.

Package identity:

- name: `occultercut`
- command: `taf-occultercut`
- kind: `tool`
- version: `1.1-r1`
- license: Apache-2.0
- upstream: https://sourceforge.net/projects/occultercut/

</details>

<details>
<summary>What This App Packages</summary>

OcculterCut segments a genome by GC composition and can classify the resulting
segments into user-defined or automatically inferred region types. It was
designed for investigating AT-rich compartments in fungal genomes and can
relate supplied gene annotations to those compartments.

The image builds the official SourceForge 1.1 source archive. Upstream's
`README.txt` still says 1.0, but the archive name, source header, and runtime
help all identify the program as 1.1.

</details>

<details>
<summary>Scope</summary>

This app supports:

- genome segmentation and GC-composition summaries
- automatic or user-defined region classification
- optional GFF3 gene-context and distance reporting
- the upstream mitochondrial-scaffold filtering workflow
- custom mitochondrial BLAST databases and gnuplot rendering

This app does not:

- validate biological suitability or repair malformed FASTA/GFF3 input
- download a current mitochondrial database during a run
- turn AT-rich compartments into evidence of a particular evolutionary cause

</details>

<details>
<summary>Container Contents</summary>

- `OcculterCut`: the upstream 1.1 C++ program and default command
- `occultercut-mito-filter`: a stable launcher for the upstream helper
- `mito_filter.sh`: an alias for the same launcher
- `blastn` and `makeblastdb`: mitochondrial search and custom database creation
- `bedtools`: aggregate scaffold coverage calculation
- `gnuplot`: optional rendering of `compositionGC.txt` or `plot.plt`
- `/opt/occultercut/share/mito-db/MITO_DB`: bundled historical fungal
  mitochondrial database
- `/opt/occultercut/share/doc/occultercut/instructions.pdf`: upstream manual

The upstream helper is patched only for container usability and correctness:
the database path is configurable, paths are quoted, reverse BLAST coordinates
are normalized, inputs to `comm` are sorted, and GFF3 filtering matches the
literal first column. The original source archive and applied patch are
preserved under `/opt/occultercut/share/source/`.

</details>

<details>
<summary>Boundaries</summary>

The smoke fixture verifies software plumbing and deterministic user-defined
grouping; it does not validate automatic model selection across real fungal
genomes. Interpret low-GC or AT-rich regions in light of assembly quality,
repeat annotation, mitochondrial contamination, and the biological question.

The packaged mitochondrial database is an upstream convenience snapshot, not
a current reference resource. Rebuild it for analyses where database recency
matters.

</details>

<details>
<summary>Testing</summary>

The smoke test covers:

- checksum, installed manual/source, version-bearing help, and dynamic linkage
- a real two-scaffold FASTA/GFF3 segmentation and region-grouping run
- a real BLAST/bedtools mitochondrial-filter run against the bundled database
- availability of the custom-database and gnuplot command paths

It does not replace full scientific validation on production datasets.

</details>

## Troubleshooting

- If grouping is not performed, inspect `compositionGC.txt` and consider a
  biologically justified manual `-i` boundary.
- If annotations are missing from outputs, confirm that GFF3 feature type is
  `CDS`, `Parent` values are consistent, and scaffold IDs match the FASTA.
- If files disappear or change unexpectedly, rerun in an empty directory;
  both upstream workflows use fixed output names.
- If mitochondrial filtering rejects a custom database, pass the database
  prefix produced by `makeblastdb`, not its FASTA file or containing folder.

## License and Citation

TAFFISH packaging: `Apache-2.0`.

Upstream license information: GPL-3.0-or-later.

TAFFISH app packaging: Apache-2.0.

OcculterCut remains under GPL-3.0-or-later. The image preserves upstream
`COPYING`, the official source archive, and the applied helper patch.

Please cite:

Testa AC, Oliver RP, Hane JK. OcculterCut: A Comprehensive Survey of AT-Rich
Regions in Fungal Genomes. Genome Biology and Evolution. 2016;8(6):2044-2064.
https://doi.org/10.1093/gbe/evw121

### Citing TAFFISH

Han K et al. [TAFFISH: shell-native command-level reproducibility for bioinformatics](https://doi.org/10.1093/bioinformatics/btag825). *Bioinformatics*. 2026;42(12):btag825.
