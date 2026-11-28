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
```

## Results (baseline)

hap.py against GIAB v4.2.1, PASS variants inside the high-confidence regions.

| Variant type | Recall | Precision | F1 | TP | FP | FN |
|---|---|---|---|---|---|---|
| SNP | 0.9996 | 0.9973 | 0.9985 | 2580 | 7 | 1 |
| INDEL | 0.9977 | 1.0000 | 0.9988 | 425 | 0 | 1 |

## Parameter comparison

Baseline frozen first, then a single HaplotypeCaller parameter changed and re-benchmarked under identical conditions (same BAM, reference, region, truth set and hap.py settings).

| Configuration | SNP F1 | SNP precision | SNP FP | SNP recall | Outcome |
|---|---|---|---|---|---|
| Baseline (default `--min-pruning 2`) | 0.998453 | 0.997295 | 7 | 0.999613 | kept |
| `--min-pruning 1` | 0.998066 | 0.996525 | 9 | 0.999613 | rejected |

INDEL metrics were identical across both configurations (F1 0.998825, 0 FP).

**Decision:** lowering `--min-pruning` to 1 retains more low-support assembly paths. It added 2 false-positive SNPs and lowered precision, while recall stayed exactly the same (2580/2581 true positives in both). The more permissive setting cost precision for no sensitivity gain, so the baseline was kept.

## Reproducing the experiment

The shell scripts use Docker and mount a shared working directory as `/work`. Set `WORKDIR` to a directory containing the following inputs (the default is the parent of the repository):

```text
reference/GRCh38_no_alt_plus_hs38d1.fa
data/HG002.chr20_10_12Mb.RG.bam
truth/HG002.chr20_10_12Mb.truth.vcf.gz
truth/HG002.chr20_10_12Mb.confident.bed
```

Prepare the corresponding reference and alignment indexes and dictionary. These large inputs are not bundled. See [software versions](configs/software_versions.txt) and [environment specification](configs/conda_environment.yml).


```bash
bash scripts/run_baseline.sh      # baseline configuration
bash scripts/run_minprune1.sh     # --min-pruning 1 variant
bash scripts/benchmark_happy.sh   # hap.py vs GIAB truth set
python scripts/compare_results.py # compare committed summary tables
```

The benchmark scripts write new summaries beneath `$WORKDIR/results/`. To compare a new run, copy its baseline and minprune1 summary CSVs to the corresponding paths in the repository's `results/` directory before running the Python comparison (requires pandas).

## Evidence and repository guide

- [scripts/](scripts/): variant calling, benchmarking and comparison.
- [configs/](configs/): software and environment documentation.
- [results/](results/): baseline and alternative hap.py summaries and comparison table.
- [logs/](logs/): execution logs.

## Limitations

This is a single-sample, targeted-region experiment. The parameter comparison is specific to this BAM, reference, region and truth set; it does not establish a universally optimal setting or clinical performance. Automated end-to-end testing is not documented.

Related project: [Nextflow germline variant calling](https://github.com/bukhtawarbashir08-tech/nextflow-germline-variant-calling).

## References

- [GATK HaplotypeCaller](https://gatk.broadinstitute.org/)
- [Genome in a Bottle](https://www.nist.gov/programs-projects/genome-bottle)
- [hap.py](https://github.com/Illumina/hap.py)
