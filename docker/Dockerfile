FROM debian:12-slim AS builder

ARG DEBIAN_FRONTEND=noninteractive
ARG OCCULTERCUT_VERSION=1.1
ARG OCCULTERCUT_SHA256=34aa8c3ef4c216435b4f722ea25f9dc431ef6937e47cfeb5afa323d451cc06ae

RUN set -eux; \
    apt-get -o Acquire::Retries=5 update; \
    for attempt in 1 2 3; do \
        if apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            ca-certificates \
            curl \
            g++ \
            make \
            patch; \
        then \
            break; \
        fi; \
        test "$attempt" -lt 3; \
        sleep "$((attempt * 5))"; \
        apt-get -o Acquire::Retries=5 update; \
    done; \
    rm -rf /var/lib/apt/lists/*

WORKDIR /tmp/occultercut-build

COPY docker/mito_filter.patch /tmp/mito_filter.patch

RUN set -eux; \
    curl -fL --retry 5 --retry-delay 2 \
      -o OcculterCut.tar.gz \
      "https://downloads.sourceforge.net/project/occultercut/OcculterCut_v${OCCULTERCUT_VERSION}.tar.gz"; \
    echo "${OCCULTERCUT_SHA256}  OcculterCut.tar.gz" | sha256sum -c -; \
    mkdir src; \
    tar -xzf OcculterCut.tar.gz -C src --strip-components=1; \
    cd src; \
    patch -p0 < /tmp/mito_filter.patch; \
    make -j"$(nproc)"; \
    strip OcculterCut; \
    install -Dm0755 OcculterCut /opt/occultercut/bin/OcculterCut; \
    install -Dm0755 mito_filter.sh /opt/occultercut/libexec/mito_filter.sh; \
    install -Dm0644 COPYING /opt/occultercut/share/licenses/occultercut/COPYING; \
    install -Dm0644 COPYING /opt/occultercut/share/doc/occultercut/COPYING; \
    install -Dm0644 README.txt /opt/occultercut/share/doc/occultercut/README.txt; \
    install -Dm0644 instructions.pdf /opt/occultercut/share/doc/occultercut/instructions.pdf; \
    install -Dm0644 Mito_DB/Mito_DB.fasta /opt/occultercut/share/mito-db/Mito_DB.fasta; \
    install -Dm0644 /tmp/mito_filter.patch /opt/occultercut/share/source/mito_filter.patch; \
    install -Dm0644 ../OcculterCut.tar.gz \
      "/opt/occultercut/share/source/OcculterCut_v${OCCULTERCUT_VERSION}.tar.gz"; \
    { \
        echo "OcculterCut ${OCCULTERCUT_VERSION}"; \
        echo "source=https://downloads.sourceforge.net/project/occultercut/OcculterCut_v${OCCULTERCUT_VERSION}.tar.gz"; \
        echo "source_sha256=${OCCULTERCUT_SHA256}"; \
        echo "build=source, g++, make"; \
        echo "taffish_patch=mito_filter database-path, BED-coordinate, sorting, quoting, and GFF3-filter fixes"; \
        echo "bundled_mito_db=upstream historical fungal mitochondrial sequences"; \
        echo "upstream_script_date=2014-02-04"; \
        echo "upstream_manual_date=2015-02-04"; \
        echo "upstream_license=GPL-3.0-or-later"; \
    } > /opt/occultercut/share/doc/occultercut/source.txt

FROM debian:12-slim

LABEL org.opencontainers.image.title="occultercut" \
      org.opencontainers.image.description="TAFFISH wrapper for OcculterCut genome GC segmentation and AT-rich region analysis" \
      org.opencontainers.image.source="https://sourceforge.net/projects/occultercut/" \
      org.opencontainers.image.licenses="Apache-2.0"

ARG DEBIAN_FRONTEND=noninteractive
ARG OCCULTERCUT_VERSION=1.1
ENV TAFFISH_ENV=TAFFISH \
    TAFFISH_NAME=occultercut \
    TAFFISH_VERSION=${OCCULTERCUT_VERSION} \
    TAFFISH_RELEASE=1

RUN set -eux; \
    apt-get -o Acquire::Retries=5 update; \
    for attempt in 1 2 3; do \
        if apt-get -o Acquire::Retries=5 install -y --no-install-recommends \
            bash \
            bedtools \
            gnuplot-nox \
            libstdc++6 \
            mawk \
            ncbi-blast+; \
        then \
            break; \
        fi; \
        test "$attempt" -lt 3; \
        sleep "$((attempt * 5))"; \
        apt-get -o Acquire::Retries=5 update; \
    done; \
    rm -rf /var/lib/apt/lists/*; \
    find /usr/share/doc /usr/share/man /usr/share/info -mindepth 1 -delete

COPY --from=builder /opt/occultercut /opt/occultercut
COPY docker/occultercut-mito-filter /opt/occultercut/bin/occultercut-mito-filter
COPY docker/occultercut-smoke.sh /opt/occultercut/share/testdata/occultercut-smoke.sh

RUN set -eux; \
    chmod 0755 \
      /opt/occultercut/bin/occultercut-mito-filter \
      /opt/occultercut/share/testdata/occultercut-smoke.sh; \
    makeblastdb \
      -dbtype nucl \
      -in /opt/occultercut/share/mito-db/Mito_DB.fasta \
      -out /opt/occultercut/share/mito-db/MITO_DB \
      -parse_seqids \
      >/tmp/occultercut-makeblastdb.log; \
    ln -s /opt/occultercut/bin/OcculterCut /usr/local/bin/OcculterCut; \
    ln -s /opt/occultercut/bin/occultercut-mito-filter /usr/local/bin/occultercut-mito-filter; \
    ln -s /opt/occultercut/bin/occultercut-mito-filter /usr/local/bin/mito_filter.sh; \
    /opt/occultercut/share/testdata/occultercut-smoke.sh identity; \
    /opt/occultercut/share/testdata/occultercut-smoke.sh main; \
    rm -f /tmp/occultercut-makeblastdb.log

WORKDIR /work
