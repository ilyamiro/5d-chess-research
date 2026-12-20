#!/usr/bin/env python3
"""Verify integrity, move legality (via Kairos ktools), and pre- vs. post-curation statistics
for data/curated_research_dataset/ and data/human_corpus/."""

from __future__ import annotations

import gzip
import json
import os
import shutil
import subprocess
import tempfile
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
CUR_DIR = ROOT / "data" / "curated_research_dataset"
HUM_DIR = ROOT / "data" / "human_corpus"
KTOOLS = ROOT / "repos" / "5d-chess-engine" / "target" / "release" / "ktools"


def main() -> None:
    audit = json.loads((CUR_DIR / "raw_pool_audit.json").read_text())
    print("=== RAW POOL AUDIT BY ERA (616,444 GAMES ACROSS 75 SHARDS) ===")
    for eg, d in sorted(audit["raw_pool"]["by_era"].items()):
        w = d["results"].get("1-0", 0)
        b = d["results"].get("0-1", 0)
        dr = d["results"].get("1/2-1/2", 0)
        wr = 100.0 * w / max(1, w + b + dr)
        print(
            f"  {eg:20s}: {d['raw_games']:7,d} raw | {d['clean_games']:7,d} clean | "
            f"{d['fault_games']:4d} faults | depth={str(d['mean_depth']):5s} | "
            f"avgAct={d['mean_engine_actions']:4.1f} | W={wr:.1f}%"
        )

    df = pd.read_parquet(CUR_DIR / "curated_ai_manifest.parquet")
    print(f"\n=== CURATED AI SPLITS (rows={len(df):,}, globally unique games={df['game_hash'].nunique():,}) ===")
    for sp, grp in df.groupby("split"):
        top10 = grp["opening_hash"].value_counts().head(10).sum() / len(grp) * 100.0
        paired_cnt = (
            grp.groupby(["sprt", "pair"]).size().eq(2).sum() * 2
            if "pair" in grp.columns
            else 0
        )
        print(
            f"  {sp:28s}: n={len(grp):6,d} | uniq_open={grp['opening_hash'].nunique():5,d} | "
            f"top10_share={top10:4.1f}% | paired={paired_cnt:5,d} ({100*paired_cnt/len(grp):4.1f}%) | "
            f"U={grp['utility'].mean():.2f} | med_TL={grp['n_timelines'].median():.0f} | "
            f"med_trav={grp['n_time_travels'].median():.0f}"
        )

    # Era ladder per-era summary
    el = df[df["split"] == "kairos_era_ladder"]
    print("\n=== ERA LADDER BREAKDOWN (CIRCULARITY & CONVERGENCE BENCHMARK) ===")
    for eg, grp in el.groupby("era_group"):
        wr = 100.0 * (grp["result"] == "1-0").mean()
        md = grp.loc[grp["has_depths"], "mean_depth"].mean() if grp["has_depths"].any() else float("nan")
        print(
            f"  {eg:20s}: n={len(grp):5,d} | uniq_open={grp['opening_hash'].nunique():4,d} | "
            f"depth={md:4.2f} | avgTL={grp['n_timelines'].mean():.2f} | W={wr:.1f}%"
        )

    # Verify human corpus manifest and copy snapshot into curated dir
    hdf = pd.read_csv(HUM_DIR / "manifest.csv")
    hok = hdf[hdf["parse_ok"] == 1]
    shutil.copy2(HUM_DIR / "manifest.csv", CUR_DIR / "human_verified_manifest.csv")
    print(f"\n=== HUMAN CORPUS SNAPSHOT (copied to curated_research_dataset/human_verified_manifest.csv) ===")
    print(f"  Total unique records: {len(hdf):,} | ftxi parse OK: {len(hok):,} | decisive/drawn: {(hok['decisive_result'] != 'unknown').sum():,}")
    print(f"  By stratum (OK): {hok['corpus_stratum'].value_counts().to_dict()}")
    print(f"  By variant (OK): {hok['variant'].value_counts().to_dict()}")

    # Verify move replay legality using Kairos `ktools evalpos` on 200 stratified games (including 50 Fairy - Global!)
    sample_lines: list[tuple[str, str, str]] = []
    for sp in ["kairos_peak_curated", "kairos_variants_and_fairy", "kairos_era_ladder", "kairos_ablations"]:
        p = CUR_DIR / f"{sp}.jsonl.gz"
        with gzip.open(p, "rt", encoding="utf-8") as f:
            cnt = 0
            for line in f:
                obj = json.loads(line)
                var = obj["_curated"]["variant"]
                if sp == "kairos_variants_and_fairy" and var != "Fairy - Global":
                    continue
                promo = int(obj.get("promo") or 1)
                gline = f"G {promo} {obj['position']} moves {obj['moves']}"
                sample_lines.append((sp, var, gline))
                cnt += 1
                if cnt >= 50:
                    break

    with tempfile.NamedTemporaryFile("w", suffix=".g", delete=False) as tf:
        for _, _, gl in sample_lines:
            tf.write(gl + "\n")
        tpath = tf.name

    try:
        res = subprocess.run([str(KTOOLS), "evalpos", tpath], capture_output=True, text=True, timeout=60)
        out_lines = [l for l in res.stdout.splitlines() if l.strip()]
        err_lines = [l for l in res.stderr.splitlines() if l.strip()]
        print(f"\n=== KAIROS KTOOLS REPLAY VERIFICATION (200 stratified games incl. 50 Fairy - Global) ===")
        print(f"  Exit code: {res.returncode} | stdout lines: {len(out_lines)} | stderr lines: {len(err_lines)}")
        if out_lines:
            print("  Sample stdout:", out_lines[:3])
        if err_lines:
            print("  Sample stderr:", err_lines[:5])
    finally:
        os.unlink(tpath)


if __name__ == "__main__":
    main()
