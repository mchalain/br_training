# Dockerfile for BuildRoot system image generation
# Usage: docker build --build-arg BR_DEFCONFIG=<defconfig_name> \
#                     --build-arg BR_VERSION=<buildroot_tag> \
#                     --build-arg BR2_EXT_TAG=<br2_external_tag> \
#                     -t buildroot-builder .

FROM ubuntu:22.04

# Constantes - URLs des dépôts
ENV BUILDROOT_URL="https://github.com/buildroot/buildroot.git" \
    BUILDROOT_DIR="/home/builder/buildroot/" \
    BUILDROOT_DL="/mnt/buildroot-dl/" \
    BR2_EXTERNAL_DIR="/home/builder/br_system/"

# Arguments de build
ARG BR_DEFCONFIG
ARG BR_VERSION

# Validation des arguments requis
RUN test -n "$BR_DEFCONFIG" || (echo "BR_DEFCONFIG is required" && exit 1)
RUN test -n "$BR_VERSION" || (echo "BR_VERSION is required" && exit 1)

# Persistance des ARG en ENV pour les étapes suivantes
ENV BR_DEFCONFIG=${BR_DEFCONFIG} \
    BR_VERSION=${BR_VERSION}

# Installation des dépendances BuildRoot
RUN apt-get update && apt-get install -y \
    bc \
    bison \
    build-essential \
    bzr \
    cpio \
    cvs \
    dosfstools \
    file \
    flex \
    g++ \
    gcc \
    git \
    libncurses5-dev \
    libssl-dev \
    locales \
    mercurial \
    perl \
    pkg-config \
    python3 \
    python3-pip \
    python3-aiohttp \
    python3-ijson \
    rsync \
    subversion \
    unzip \
    zip \
    wget \
    vim \
    sqlite3 \
    && rm -rf /var/lib/apt/lists/* \
    && locale-gen en_US.UTF-8

ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8

# Clone BuildRoot avec uniquement le tag spécifié (shallow clones

# Répertoires pour les volumes
RUN mkdir -p ${BUILDROOT_DL}

# Création de l'utilisateur de build (BuildRoot refuse de tourner en root)
RUN useradd -m -s /bin/bash builder
USER builder
WORKDIR /home/builder


# Clone BR2_EXTERNAL avec le tag spécifié
RUN mkdir -p ${BR2_EXTERNAL_DIR}
RUN git -C ${BR2_EXTERNAL_DIR} config --global --add safe.directory ${BUILDROOT_DIR}

# Répertoires pour les volumes
RUN mkdir -p /home/builder/output_${BR_DEFCONFIG}

# Script de build
USER root
RUN cat > /home/builder/build.sh << 'EOF'
#!/bin/bash
set -e

echo "=== BuildRoot Build Script ==="
echo "BR_DEFCONFIG: ${BR_DEFCONFIG}"
echo "BR_VERSION: ${BR_VERSION}"
echo ""

if [ ! -f ${BUILDROOT_DIR}/Makefile ]; then
  git clone --depth 1 --branch ${BR_VERSION} ${BUILDROOT_URL} ${BUILDROOT_DIR}
fi

OUTPUTDIR=/home/builder/output_${BR_DEFCONFIG}/
mkdir -p ${BR2_EXTERNAL_DIR}output_${BR_DEFCONFIG}

export BR2_EXTERNAL=${BR2_EXTERNAL_DIR}
# Configuration initiale avec BR2_EXTERNAL
if [ ! -f ${OUTPUTDIR}/.config ]; then
  echo "=== Starting main configuration with ${BR_DEFCONFIG} ==="
  make -C ${BUILDROOT_DIR} O="${OUTPUTDIR}"  ${BR_DEFCONFIG}_defconfig

  # Configuration des chemins pour dl et output
  sed -i "/^BR2_DL_DIR=.*/d" ${OUTPUTDIR}.config
  echo "BR2_DL_DIR=\"${BUILDROOT_DL}\"" >> ${OUTPUTDIR}.config
fi

cd ${OUTPUTDIR}

# Construction principale
echo "=== Starting main build ==="
make

# Génération du SDK
echo "=== Generating SDK ==="
make sdk

cp -r ${OUTPUTDIR}images/  ${BR2_EXTERNAL_DIR}output_${BR_DEFCONFIG}/
cp ${OUTPUTDIR}.config  ${BR2_EXTERNAL_DIR}output_${BR_DEFCONFIG}/
cp ${OUTPUTDIR}Makefile  ${BR2_EXTERNAL_DIR}output_${BR_DEFCONFIG}/
ls ${BR2_EXTERNAL_DIR}output_${BR_DEFCONFIG}/

EOF

RUN chmod +x /home/builder/build.sh && chown builder:builder /home/builder/build.sh

USER builder

# Point d'entrée
ENTRYPOINT ["/home/builder/build.sh"]
