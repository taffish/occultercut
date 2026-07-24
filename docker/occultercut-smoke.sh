#!/bin/sh
set -eu

mode=${1:-all}

identity_smoke() {
    OcculterCut -h 2>&1 | grep -F "OcculterCut v 1.1" >/dev/null
    OcculterCut -h 2>&1 | grep -F "USAGE: OcculterCut -f <fasta>" >/dev/null
    occultercut-mito-filter --help 2>&1 | grep -F "BLAST nucleotide database prefix" >/dev/null
    blastn -version 2>&1 | grep -F "blastn:" >/dev/null
    makeblastdb -version 2>&1 | grep -F "makeblastdb:" >/dev/null
    bedtools --version 2>&1 | grep -F "bedtools v" >/dev/null
    gnuplot --version 2>&1 | grep -F "gnuplot" >/dev/null
    grep -F \
      "source_sha256=34aa8c3ef4c216435b4f722ea25f9dc431ef6937e47cfeb5afa323d451cc06ae" \
      /opt/occultercut/share/doc/occultercut/source.txt >/dev/null
    printf '%s  %s\n' \
      "34aa8c3ef4c216435b4f722ea25f9dc431ef6937e47cfeb5afa323d451cc06ae" \
      "/opt/occultercut/share/source/OcculterCut_v1.1.tar.gz" \
      | sha256sum -c - >/dev/null
    ldd "$(command -v OcculterCut)" > /tmp/taf-occultercut-ldd.txt
    if grep -F "not found" /tmp/taf-occultercut-ldd.txt; then
        rm -f /tmp/taf-occultercut-ldd.txt
        return 1
    fi
    rm -f /tmp/taf-occultercut-ldd.txt
}

main_smoke() {
    tmp=$(mktemp -d /tmp/taf-occultercut-main-XXXXXX)
    trap 'rm -rf "$tmp"' EXIT HUP INT TERM
    cd "$tmp"

    awk 'BEGIN {
        print ">at_scaffold"
        for (i=0; i<1000; i++) printf "AATTATAT"
        print ""
        print ">gc_scaffold"
        for (i=0; i<1000; i++) printf "GGCCATGC"
        print ""
    }' > genome.fa

    printf '##gff-version 3\nat_scaffold\tTAFFISH\tCDS\t100\t399\t.\t+\t0\tID=exon:G01:1;Parent=G01;\ngc_scaffold\tTAFFISH\tCDS\t100\t399\t.\t+\t0\tID=exon:G02:1;Parent=G02;\n' > genes.gff3

    OcculterCut -f genome.fa -a genes.gff3 -i 40 >stdout.txt 2>stderr.txt

    test -s compositionGC.txt
    test -s regions.gff3
    test -s myGenome.txt
    test -s groupedRegions.gff3
    test -s groupedGenes.gff3
    test -s distances.txt
    test -s nuc_frequencies.R0
    test -s nuc_frequencies.R1
    grep -F "Regions_grouped_by: User" myGenome.txt >/dev/null
    grep -F "Proportion_of_genome: 50" myGenome.txt >/dev/null
    grep -F "at_scaffold" groupedRegions.gff3 >/dev/null
    grep -F "gc_scaffold" groupedRegions.gff3 >/dev/null
    grep -F "R0_region" groupedRegions.gff3 >/dev/null
    grep -F "R1_region" groupedRegions.gff3 >/dev/null

    cd /
    rm -rf "$tmp"
    trap - EXIT HUP INT TERM
}

mito_smoke() {
    tmp=$(mktemp -d /tmp/taf-occultercut-mito-XXXXXX)
    trap 'rm -rf "$tmp"' EXIT HUP INT TERM
    cd "$tmp"

    awk '
        BEGIN { sequence = 0 }
        /^>/ {
            if (sequence) exit
            sequence = 1
            print ">mito_scaffold"
            next
        }
        sequence { print }
    ' /opt/occultercut/share/mito-db/Mito_DB.fasta > mixed.fa

    awk 'BEGIN {
        print ">genome_scaffold"
        for (i=0; i<250; i++) printf "NNNNNNNN"
        print ""
    }' >> mixed.fa

    printf '##gff-version 3\nmito_scaffold\tTAFFISH\tCDS\t100\t399\t.\t+\t0\tID=exon:M01:1;Parent=M01;\ngenome_scaffold\tTAFFISH\tCDS\t100\t399\t.\t+\t0\tID=exon:G01:1;Parent=G01;\n' > genes.gff3

    occultercut-mito-filter \
      --db /opt/occultercut/share/mito-db/MITO_DB \
      mixed.fa genes.gff3 \
      >stdout.txt 2>stderr.txt

    test -s mito.fasta
    test -s genome.fasta
    test -s annotation_noMito.gff3
    grep -F ">mito_scaffold" mito.fasta >/dev/null
    grep -F ">genome_scaffold" genome.fasta >/dev/null
    grep -F "genome_scaffold" annotation_noMito.gff3 >/dev/null
    if grep -F "mito_scaffold" genome.fasta; then
        return 1
    fi
    if grep -F "mito_scaffold" annotation_noMito.gff3; then
        return 1
    fi

    cd /
    rm -rf "$tmp"
    trap - EXIT HUP INT TERM
}

plot_smoke() {
    tmp=$(mktemp -d /tmp/taf-occultercut-plot-XXXXXX)
    trap 'rm -rf "$tmp"' EXIT HUP INT TERM
    cd "$tmp"

    printf '10 0.15\n20 0.35\n30 0.25\n40 0.25\n' > compositionGC.txt
    gnuplot -e \
      "set terminal pngcairo size 480,320; set output 'compositionGC.png'; plot 'compositionGC.txt' with boxes"
    test -s compositionGC.png
    dd if=compositionGC.png bs=8 count=1 2>/dev/null | grep -aF "PNG" >/dev/null

    cd /
    rm -rf "$tmp"
    trap - EXIT HUP INT TERM
}

case "$mode" in
    identity)
        identity_smoke
        ;;
    main)
        main_smoke
        ;;
    mito)
        mito_smoke
        ;;
    plot)
        plot_smoke
        ;;
    all)
        identity_smoke
        main_smoke
        mito_smoke
        plot_smoke
        ;;
    *)
        printf 'unknown smoke mode: %s\n' "$mode" >&2
        exit 2
        ;;
esac
