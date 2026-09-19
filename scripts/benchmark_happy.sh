#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKDIR="${WORKDIR:-$(cd "$REPO_DIR/.." && pwd)}"

IMAGE="genonet/hap-py:0.3.15"

run_benchmark () {
    QUERY="$1"
    OUTPUT="$2"

    mkdir -p "$WORKDIR/results/$(dirname "$OUTPUT")"

    docker run --rm \
      -v "$WORKDIR":/work \
      "$IMAGE" \
      /work/truth/HG002.chr20_10_12Mb.truth.vcf.gz \
      "$QUERY" \
      -f /work/truth/HG002.chr20_10_12Mb.confident.bed \
      -r /work/reference/GRCh38_no_alt_plus_hs38d1.fa \
      -o "/work/results/$OUTPUT" \
      --threads 4
}

run_benchmark \
  /work/results/baseline/HG002.baseline.vcf.gz \
  happy_baseline/HG002.baseline

run_benchmark \
  /work/results/minprune1/HG002.minprune1.vcf.gz \
  happy_minprune1/HG002.minprune1
