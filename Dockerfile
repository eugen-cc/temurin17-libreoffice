FROM eclipse-temurin:17-jre-ubi10-minimal

ARG LIBREOFFICE_VERSION=26.2.4
ARG IMAGE_VERSION=1.0.0
ARG IMAGE_AUTHOR="STPLF"

ARG TARGETARCH

# Metadata labels
LABEL org.opencontainers.image.title="temurin17-libreoffice" \
      org.opencontainers.image.description="Eclipse Temurin 17 JRE with LibreOffice headless on Red Hat Universal Base Image (UBI) minimal" \
      org.opencontainers.image.authors="${IMAGE_AUTHOR}" \
      org.opencontainers.image.url="https://hub.docker.com/r/stplf/temurin17-libreoffice" \
      org.opencontainers.image.source="https://hub.docker.com/r/stplf/temurin17-libreoffice" \
      org.opencontainers.image.version="${IMAGE_VERSION}" \
      org.opencontainers.image.licenses="GPL-2.0-only WITH Classpath-exception-2.0 AND MPL-2.0"



# Install required tools and system dependencies for LibreOffice headless
RUN microdnf update -y && \
    microdnf install -y tar gzip binutils zstd xz curl ca-certificates \
    fontconfig dbus-libs cups-libs mesa-libGL libSM libICE \
    libXrender libXext libX11 nss cairo pango gdk-pixbuf2 atk alsa-lib \
    libXinerama libXrandr libXt libxslt && \
    microdnf clean all

# Download, extract, and manually unpack/install the DEB packages (since UBI is RPM-based)
RUN if [ "$TARGETARCH" = "arm64" ]; then \
        URL_ARCH="aarch64"; \
        FILE_ARCH="aarch64"; \
    else \
        URL_ARCH="x86_64"; \
        FILE_ARCH="x86-64"; \
    fi && \
    (curl -L -f -o /tmp/libreoffice.tar.gz "https://downloadarchive.documentfoundation.org/libreoffice/old/${LIBREOFFICE_VERSION}/deb/${URL_ARCH}/LibreOffice_${LIBREOFFICE_VERSION}_Linux_${FILE_ARCH}_deb.tar.gz" || \
     curl -L -f -o /tmp/libreoffice.tar.gz "https://download.documentfoundation.org/libreoffice/stable/${LIBREOFFICE_VERSION}/deb/${URL_ARCH}/LibreOffice_${LIBREOFFICE_VERSION}_Linux_${FILE_ARCH}_deb.tar.gz") && \
    cd /tmp && \
    tar -xzf libreoffice.tar.gz && \
    mkdir -p lo_extracted && \
    for deb in LibreOffice_*_deb/DEBS/*.deb; do \
        cd lo_extracted && \
        ar x ../"$deb" && \
        tar -xf data.tar.* -C / && \
        rm -f * && \
        cd ..; \
    done && \
    rm -rf libreoffice.tar.gz LibreOffice_* lo_extracted



# Create a symlink to make libreoffice accessible in the PATH
RUN ln -s /opt/libreoffice*/program/soffice /usr/bin/libreoffice


