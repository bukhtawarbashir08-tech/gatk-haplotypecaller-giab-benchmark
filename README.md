# GATK HaplotypeCaller Optimization & GIAB Benchmarking

Reproducible short-read variant-calling benchmark using **GATK HaplotypeCaller**, **GIAB HG002**, **hap.py**, **Docker**, and Python-based experiment comparison.

## Benchmark

- Sample: HG002 / NA24385
- Reference: GRCh38 no-alt + hs38d1
- Region: chr20:10,000,000-12,000,000
- Truth set: GIAB v4.2.1
- Variant caller: GATK HaplotypeCaller 4.7.0.0
- Benchmarking: hap.py 0.3.15
- Workflow: Linux + Docker + Conda

## Workflow

```text
HG002 BAM
   |
   v
BAM / reference / truth-set validation
   |
   v
GATK HaplotypeCaller
   |
   v
GenotypeGVCFs
   |
   v
hap.py vs GIAB truth set
   |
   v
SNP / INDEL precision-recall analysis
   |
   v
Controlled parameter comparison

cat > README.md <<'EOF'
cat > README.md <<'EOF'
