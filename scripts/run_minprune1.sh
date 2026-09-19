#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKDIR="${WORKDIR:-$(cd "$REPO_DIR/.." && pwd)}"

IMAGE="broadinstitute/gatk:4.7.0.0"
REGION="chr20:10000000-12000000"
REF="/work/reference/GRCh38_no_alt_plus_hs38d1.fa"
BAM="/work/data/HG002.chr20_10_12Mb.RG.bam"

mkdir -p "$WORKDIR/results/minprune1"

docker run --rm \
  -v "$WORKDIR":/work \
  "$IMAGE" \
  gatk HaplotypeCaller \
  -R "$REF" \
  -I "$BAM" \
  -L "$REGION" \
  --min-pruning 1 \
  -ERC GVCF \
  -O /work/results/minprune1/HG002.minprune1.g.vcf.gz

docker run --rm \
  -v "$WORKDIR":/work \
  "$IMAGE" \
  gatk GenotypeGVCFs \
  -R "$REF" \
  -V /work/results/minprune1/HG002.minprune1.g.vcf.gz \
  -L "$REGION" \
  -O /work/results/minprune1/HG002.minprune1.vcf.gz
