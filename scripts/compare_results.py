#!/usr/bin/env python3

from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]

baseline = pd.read_csv(ROOT / "results/HG002.baseline.summary.csv")
alternative = pd.read_csv(ROOT / "results/HG002.minprune1.summary.csv")

baseline = baseline[baseline["Filter"] == "PASS"].set_index("Type")
alternative = alternative[alternative["Filter"] == "PASS"].set_index("Type")

rows = []

for variant_type in ["SNP", "INDEL"]:
    rows.append({
        "Type": variant_type,
        "Baseline Precision": baseline.loc[variant_type, "METRIC.Precision"],
        "Alt Precision": alternative.loc[variant_type, "METRIC.Precision"],
        "Baseline Recall": baseline.loc[variant_type, "METRIC.Recall"],
        "Alt Recall": alternative.loc[variant_type, "METRIC.Recall"],
        "Baseline FP": int(baseline.loc[variant_type, "QUERY.FP"]),
        "Alt FP": int(alternative.loc[variant_type, "QUERY.FP"]),
        "Baseline FN": int(baseline.loc[variant_type, "TRUTH.FN"]),
        "Alt FN": int(alternative.loc[variant_type, "TRUTH.FN"]),
    })

comparison = pd.DataFrame(rows)

print(comparison.to_string(index=False))

comparison.to_csv(
    ROOT / "results/baseline_vs_minprune1.csv",
    index=False
)
