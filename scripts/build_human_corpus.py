#!/usr/bin/env python3
"""Build a unified, deduplicated, ftxi-verified human 5D Chess corpus in data/human_corpus/
from all collected human archives:
  1. SuZero-5DChess/5dc_database (795 audited games: t0database + icemoe game.toml)
  2. Live 5D Chess Games Database Google Sheet (all 4 tabs: Turn Zero, Defended Pawn,
     Reversed Royalty, Princess)
  3. Embedded chessin5d.net LZUTF8-compressed import URLs & raw PGN cells from
     5D Chess League Seasons 2-5 spreadsheets
  4. Pogchamps S4 Google Doc game records
  5. mauer01 personal Turn Zero archive (data/discord_downloads/t0.zip, 3,361 .5dpgn files)
  6. 5D Chess Lab public human games (data/hf_kairos_games/human/site_human_games.jsonl)
"""

from __future__ import annotations

import base64
import csv
import glob
import hashlib
import json
import os
import re
import urllib.parse
import urllib.request
import zipfile
import xml.etree.ElementTree as ET
from collections import Counter
from pathlib import Path

import engine

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "data" / "human_corpus"
PGN_DIR = OUT_DIR / "pgn"
NS = {"s": "http://schemas.openxmlformats.org/spreadsheetml/2006/main"}

PRINCESS_TZ_HEADER = (
    '[Board "custom"]\n'
    '[Mode "5D"]\n'
    '[r*nbsk*bnr*/p*p*p*p*p*p*p*p*/8/8/8/8/P*P*P*P*P*P*P*P*/R*NBSK*BNR*:0:0:b]\n'
    '[r*nbsk*bnr*/p*p*p*p*p*p*p*p*/8/8/8/8/P*P*P*P*P*P*P*P*/R*NBSK*BNR*:0:1:w]\n'
)
PRINCESS_STD_HEADER = (
    '[Board "custom"]\n'
    '[Mode "5D"]\n'
    '[r*nbsk*bnr*/p*p*p*p*p*p*p*p*/8/8/8/8/P*P*P*P*P*P*P*P*/R*NBSK*BNR*:0:1:w]\n'
)


def decompress_lzutf8(data: bytes) -> str:
    """Exact LZUTF8 byte-stream decompression (used by chessin5d.net ?import= URLs)."""
    out = bytearray()
    i = 0
    n = len(data)
    while i < n:
        b = data[i]
        if b < 0xC0:
            out.append(b)
            i += 1
        elif b < 0xE0:
            # 2-byte pointer: length = b & 0x1F (0..31), distance = next byte (1..255)
            if i + 1 >= n:
                break
            length = b & 0x1F
            dist = data[i + 1]
            i += 2
            if dist == 0 or dist > len(out):
                raise ValueError(f"Invalid LZUTF8 2-byte distance {dist} at len {len(out)}")
            start = len(out) - dist
            for j in range(length):
                out.append(out[start + j])
        elif b < 0xF0:
            # 3-byte pointer: length = b & 0x0F + ?, actually in LZUTF8:
            # 1110xxxx dddddddd dddddddd -> length = b & 0x1F? Wait: LZUTF8 spec:
            # 2-byte: 110LLLLL DDDDDDDD (dist < 256, len 4..31)
            # 3-byte: 1110LLLL DDDDDDDD DDDDDDDD (wait: LZUTF8 actually uses
            #   0xC0..0xDF -> 110 + 5-bit len, 1-byte dist;
            #   0xE0..0xFF -> 111 + 5-bit len, 2-byte big-endian dist!)
            if i + 2 >= n:
                break
            length = b & 0x1F
            dist = (data[i + 1] << 8) | data[i + 2]
            i += 3
            if dist == 0 or dist > len(out):
                raise ValueError(f"Invalid LZUTF8 3-byte distance {dist} at len {len(out)}")
            start = len(out) - dist
            for j in range(length):
                out.append(out[start + j])
        else:
            if i + 2 >= n:
                break
            length = b & 0x1F
            dist = (data[i + 1] << 8) | data[i + 2]
            i += 3
            if dist == 0 or dist > len(out):
                raise ValueError(f"Invalid LZUTF8 3-byte distance {dist} at len {len(out)}")
            start = len(out) - dist
            for j in range(length):
                out.append(out[start + j])
    return out.decode("utf-8", errors="replace")


def decode_chessin5d_import(url: str) -> str:
    q = url.split("import=", 1)[1]
    q = urllib.parse.unquote(q)
    # Strip any trailing non-base64 fragments
    q = re.split(r"[&#\s]", q)[0]
    q_std = q.replace("-", "+").replace("_", "/")
    pad = (-len(q_std)) % 4
    raw = base64.b64decode(q_std + "=" * pad)
    try:
        dec = decompress_lzutf8(raw)
        if "[Board" in dec or "1." in dec:
            return dec
    except Exception:
        pass
    return raw.decode("utf-8", errors="replace")


def parse_xlsx_tabs(path: Path) -> dict[str, list[dict[str, str]]]:
    out: dict[str, list[dict[str, str]]] = {}
    with zipfile.ZipFile(path) as z:
        shared: list[str] = []
        if "xl/sharedStrings.xml" in z.namelist():
            root = ET.fromstring(z.read("xl/sharedStrings.xml"))
            for si in root.findall("s:si", NS):
                shared.append("".join(t.text or "" for t in si.findall(".//s:t", NS)))
        wb = ET.fromstring(z.read("xl/workbook.xml"))
        rels = ET.fromstring(z.read("xl/_rels/workbook.xml.rels"))
        rid_to_target = {r.attrib["Id"]: r.attrib["Target"] for r in rels}
        for sh in wb.findall(".//s:sheet", NS):
            name = sh.attrib["name"]
            rid = sh.attrib["{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id"]
            target = rid_to_target[rid]
            if not target.startswith("xl/"):
                target = "xl/" + target.lstrip("/")
            if target not in z.namelist():
                continue
            sroot = ET.fromstring(z.read(target))
            rows = []
            for row in sroot.findall(".//s:sheetData/s:row", NS):
                rmap: dict[str, str] = {}
                for c in row.findall("s:c", NS):
                    ref = c.attrib.get("r", "")
                    m = re.match(r"[A-Z]+", ref)
                    col = m.group(0) if m else ""
                    t = c.attrib.get("t")
                    v_el = c.find("s:v", NS)
                    is_el = c.find("s:is", NS)
                    val = ""
                    if t == "s" and v_el is not None and v_el.text:
                        val = shared[int(v_el.text)]
                    elif t == "inlineStr" and is_el is not None:
                        val = "".join(x.text or "" for x in is_el.findall(".//s:t", NS))
                    elif v_el is not None and v_el.text:
                        val = v_el.text
                    rmap[col] = val.strip()
                if any(rmap.values()):
                    rows.append(rmap)
            out[name] = rows
    return out


def normalize_movetext(pgn_text: str) -> str:
    """Canonical move-sequence key insensitive to whitespace, clocks, capture x, and annotations."""
    lines = []
    in_moves = False
    for line in pgn_text.splitlines():
        s = line.strip()
        if not s:
            continue
        if not in_moves and s.startswith("[") and s.endswith("]"):
            continue
        in_moves = True
        lines.append(s)
    body = " ".join(lines)
    body = re.sub(r"\{[^}]*\}", "", body)
    body = re.sub(r"\b\d+\.", "", body)
    body = re.sub(r"[~+#*?!]", "", body)
    body = re.sub(r"\b(1-0|0-1|1/2-1/2|0-0)\b", "", body)
    body = re.sub(r"([a-h][1-8])x([a-h][1-8])", r"\1\2", body)
    body = re.sub(r"x\(([-0-9]+T[-0-9]+)\)", r"(\1)", body)
    body = re.sub(r"\s+", "", body)
    return body.lower()


def extract_clock_info(pgn_text: str) -> tuple[str, str]:
    m = re.search(r"1\.\s*\{(\d+):(\d+)\}", pgn_text)
    if not m:
        return "", "unknown"
    mins = int(m.group(1))
    if mins <= 2:
        return str(mins), "bullet"
    if mins <= 5:
        return str(mins), "blitz"
    if mins <= 10:
        return str(mins), "rapid"
    if mins <= 25:
        return str(mins), "classical"
    return str(mins), "long"


def inspect_ftxi(pgn_text: str) -> tuple[bool, str | None, str, int, int]:
    try:
        g = engine.game.from_pgn(pgn_text)
        st = str(g.get_match_status()).split(".")[-1]
        n_boards = len(g.get_current_boards())
        n_turns = len(re.findall(r"(?:^|\n)\s*\d+\.", pgn_text))
        return True, None, st, n_turns, n_boards
    except Exception as e:
        n_turns = len(re.findall(r"(?:^|\n)\s*\d+\.", pgn_text))
        return False, str(e)[:140], "PARSE_FAIL", n_turns, 0


def try_parse_ftxi(pgn_text: str) -> tuple[bool, str | None]:
    ok, err, _, _, _ = inspect_ftxi(pgn_text)
    return ok, err


def reconcile_result(tag_res: str, ftxi_status: str) -> str:
    tag = (tag_res or "").strip()
    if tag in ("1-0", "0-1", "1/2-1/2"):
        return tag
    if ftxi_status == "WHITE_WINS":
        return "1-0"
    if ftxi_status == "BLACK_WINS":
        return "0-1"
    if ftxi_status == "STALEMATE":
        return "1/2-1/2"
    return "unknown"


def clean_pogchamps_gdoc_pgn(raw_txt: str) -> list[tuple[str, str, str, str]]:
    """Extract (white, black, result, clean_pgn) from Pogchamps S4 Google Doc text."""
    results = []
    # Find game result hint in prose
    w_name, b_name, res = "", "", ""
    m_vs = re.search(r"([A-Za-z0-9_.\-]+)\s+vs\s+([A-Za-z0-9_.\-]+)\s*,?\s*([01]\s*[:\-]\s*[01])", raw_txt, re.I)
    if m_vs:
        w_name, b_name = m_vs.group(1), m_vs.group(2)
        res = m_vs.group(3).replace(":", "-").replace(" ", "")

    # Extract contiguous block of header tags + numbered move lines
    lines = [ln.strip() for ln in raw_txt.splitlines()]
    headers = [ln for ln in lines if ln.startswith("[") and ln.endswith("]")]
    move_lines = []
    in_moves = False
    for ln in lines:
        if re.match(r"^\d+\.", ln):
            in_moves = True
            move_lines.append(ln)
        elif in_moves:
            if not ln:
                continue
            # Stop when prose commentary starts (e.g. "Analysis", "Move 1", etc.)
            if re.match(r"^[A-Za-z]{4,}\s", ln) and "(" not in ln and "/" not in ln:
                break
            if re.match(r"^\d+\.", ln) or "(" in ln or "/" in ln:
                move_lines.append(ln)
            else:
                break

    if not move_lines:
        return results

    # Keep only valid header tags if present, else standard Turn Zero
    hdr_block = "\n".join(headers) + "\n" if headers else '[Board "Standard - Turn Zero"]\n[Mode "5D"]\n'
    if w_name and "[White " not in hdr_block:
        hdr_block += f'[White "{w_name}"]\n'
    if b_name and "[Black " not in hdr_block:
        hdr_block += f'[Black "{b_name}"]\n'
    if res and "[Result " not in hdr_block:
        hdr_block += f'[Result "{res}"]\n'
    pgn = hdr_block + "\n" + "\n".join(move_lines) + "\n"
    results.append((w_name, b_name, res, pgn))
    return results


def main() -> None:
    PGN_DIR.mkdir(parents=True, exist_ok=True)
    for old in PGN_DIR.glob("*.5dpgn"):
        old.unlink()

    candidates = []  # (priority, source, variant, white, black, result, date, event, pgn)

    # 1. Audited 795 games from SuZero-5DChess/5dc_database/online/ (highest priority = 0)
    for p in sorted((ROOT / "repos" / "5dc_database" / "online").glob("*.5dpgn")):
        txt = p.read_text(encoding="utf-8", errors="replace")
        hdr = dict(re.findall(r'^\[(\w+)\s+"([^"]*)"\]', txt, re.M))
        candidates.append((
            0,
            f"5dc_database:{p.name}",
            hdr.get("Variant", hdr.get("Board", "Standard - Turn Zero")),
            hdr.get("White", ""),
            hdr.get("Black", ""),
            hdr.get("Result", ""),
            hdr.get("Date", ""),
            hdr.get("OriginalEvent", hdr.get("Event", "")),
            txt,
        ))

    # 2. Live 5D Chess Games Database (all 4 tabs!)
    tab_to_board = {
        "Turn Zero": "Standard - Turn Zero",
        "Defended Pawn": "Standard - Defended Pawn",
        "Reverse Royalty": "Standard - Reversed Royalty",
        "Princess": "Standard - Princess (Turn Zero)",
    }
    live_tabs = parse_xlsx_tabs(ROOT / "data" / "live_sheets" / "5d_chess_games_database.xlsx")
    for tab, rows in live_tabs.items():
        board_label = tab_to_board.get(tab, f"Standard - {tab}")
        for idx, r in enumerate(rows[1:], start=1):
            mv = r.get("D", "").strip()
            if not mv or not re.search(r"1\.", mv):
                continue
            w, b = r.get("B", ""), r.get("C", "")
            rw, rb = r.get("E", ""), r.get("F", "")
            res = ""
            if rw in ("1", "1.0") and rb in ("0", "0.0"):
                res = "1-0"
            elif rw in ("0", "0.0") and rb in ("1", "1.0"):
                res = "0-1"
            elif rw in ("0.5", "1/2") and rb in ("0.5", "1/2"):
                res = "1/2-1/2"
            dt, ev = r.get("G", ""), r.get("H", "")

            meta = ""
            if w: meta += f'[White "{w}"]\n'
            if b: meta += f'[Black "{b}"]\n'
            if res: meta += f'[Result "{res}"]\n'
            if ev: meta += f'[Event "{ev}"]\n'

            if tab == "Princess":
                # Try Turn Zero Princess first, fallback to Standard Princess if needed
                pgn_tz = PRINCESS_TZ_HEADER + meta + "\n" + mv + "\n"
                ok_tz, _ = try_parse_ftxi(pgn_tz)
                if ok_tz:
                    pgn = pgn_tz
                else:
                    pgn_std = PRINCESS_STD_HEADER + meta + "\n" + mv + "\n"
                    ok_std, _ = try_parse_ftxi(pgn_std)
                    pgn = pgn_std if ok_std else pgn_tz
                    if ok_std:
                        board_label = "Standard - Princess"
            else:
                pgn = f'[Board "{board_label}"]\n[Mode "5D"]\n' + meta + "\n" + mv + "\n"

            candidates.append((1, f"live_sheet:{tab}:{r.get('A', idx)}", board_label, w, b, res, dt, ev, pgn))

    # 3. Embedded chessin5d.net LZUTF8 import URLs + Pogchamps S4 Google Docs
    seen_urls: set[str] = set()
    for path in sorted((ROOT / "data" / "tournament_sheets").glob("*.xlsx")):
        fname = path.name
        with zipfile.ZipFile(path) as z:
            for name in z.namelist():
                if name.endswith(".rels") or name.startswith("xl/sharedStrings") or name.startswith("xl/worksheets/sheet"):
                    data = z.read(name).decode("utf-8", errors="ignore")
                    for u in re.findall(r'https?://[^\s"<>&]+', data):
                        if u in seen_urls:
                            continue
                        if "import=" in u:
                            seen_urls.add(u)
                            try:
                                dec = decode_chessin5d_import(u)
                                if "1." in dec:
                                    hdr = dict(re.findall(r'^\[(\w+)\s+"([^"]*)"\]', dec, re.M))
                                    var = hdr.get("Board", hdr.get("Variant", "Standard - Turn Zero"))
                                    candidates.append((
                                        2,
                                        f"sheet_import:{fname}",
                                        var,
                                        hdr.get("White", ""),
                                        hdr.get("Black", ""),
                                        hdr.get("Result", ""),
                                        hdr.get("Date", ""),
                                        fname.replace(".xlsx", ""),
                                        dec.strip() + "\n",
                                    ))
                            except Exception as e:
                                print(f"LZUTF8 decode fail ({fname}): {e}")
                        elif "pogchamps_s4" in fname and "docs.google.com/document/d/" in u:
                            seen_urls.add(u)
                            m_id = re.search(r"/document/d/([a-zA-Z0-9_-]+)", u)
                            if m_id:
                                doc_id = m_id.group(1)
                                try:
                                    req = urllib.request.Request(
                                        f"https://docs.google.com/document/d/{doc_id}/export?format=txt",
                                        headers={"User-Agent": "Mozilla/5.0"},
                                    )
                                    txt = urllib.request.urlopen(req, timeout=15).read().decode("utf-8-sig", errors="replace")
                                    for w_n, b_n, res, cpgn in clean_pogchamps_gdoc_pgn(txt):
                                        hdr = dict(re.findall(r'^\[(\w+)\s+"([^"]*)"\]', cpgn, re.M))
                                        candidates.append((
                                            2,
                                            f"pogchamps_s4:{doc_id}",
                                            hdr.get("Board", hdr.get("Variant", "Standard - Turn Zero")),
                                            w_n or hdr.get("White", ""),
                                            b_n or hdr.get("Black", ""),
                                            res or hdr.get("Result", ""),
                                            hdr.get("Date", ""),
                                            "Pogchamps S4",
                                            cpgn,
                                        ))
                                except Exception as e:
                                    print(f"Pogchamps fetch fail ({doc_id}): {e}")

    # 4. Raw PGN cells in league_s4_pairings.xlsx
    s4_tabs = parse_xlsx_tabs(ROOT / "data" / "tournament_sheets" / "league_s4_pairings.xlsx")
    for tab, rows in s4_tabs.items():
        for ri, r in enumerate(rows):
            for col, val in r.items():
                if "1." in val and ("(0T1)" in val or "/" in val) and len(val) > 40:
                    pgn = val if ("[Board" in val or "[Variant" in val) else f'[Board "Standard - Turn Zero"]\n[Mode "5D"]\n\n{val}\n'
                    candidates.append((2, f"league_s4_cell:{tab}:{ri}", "Standard - Turn Zero", "", "", "", "", "League S4", pgn))

    # 5. mauer01 personal Turn Zero archive (data/discord_downloads/t0.zip)
    t0_zip = ROOT / "data" / "discord_downloads" / "t0.zip"
    if t0_zip.exists():
        with zipfile.ZipFile(t0_zip) as zf:
            for info in sorted(zf.infolist(), key=lambda x: x.filename):
                if info.is_dir() or not info.filename.lower().endswith(".txt") or info.filename == "t0/log.txt":
                    continue
                txt = zf.read(info).decode("utf-8", errors="replace")
                if not re.search(r"1\.", txt):
                    continue
                hdr = dict(re.findall(r'^\[(\w+)\s+"([^"]*)"\]', txt, re.M))
                parts = info.filename.split("/")
                sub = parts[1] if len(parts) >= 3 else "root"
                ev = hdr.get("Event", "") or (f"folder:{sub}" if sub != "unsorted" else "")
                candidates.append((
                    3,
                    f"mauer01_t0:{info.filename}",
                    "Standard - Turn Zero",
                    hdr.get("White", ""),
                    hdr.get("Black", ""),
                    hdr.get("Result", ""),
                    hdr.get("Date", ""),
                    ev,
                    txt,
                ))

    # 6. 5D Chess Lab public human games (PlankfullFire/kairos-5d-chess-games)
    hf_human = ROOT / "data" / "hf_kairos_games" / "human" / "site_human_games.jsonl"
    if hf_human.exists():
        for line in hf_human.read_text(encoding="utf-8", errors="replace").splitlines():
            if not line.strip():
                continue
            obj = json.loads(line)
            rec_pgn = (obj.get("record") or "").strip()
            if not rec_pgn:
                continue
            gid_src = obj.get("id", "unknown")
            var = obj.get("variant") or "Standard - Turn Zero"
            candidates.append((
                1,
                f"5d_chess_lab:{gid_src}",
                var,
                obj.get("white_name") or "",
                obj.get("black_name") or "",
                obj.get("result") or "",
                (obj.get("created_at") or "")[:10].replace("-", "."),
                "5D Chess Lab",
                rec_pgn + "\n",
            ))

    # Deduplicate STRICTLY by canonical movetext hash (regardless of variant header spelling!)
    unique: dict[str, tuple[bool, str | None, str, int, int, tuple]] = {}
    for rec in sorted(candidates, key=lambda x: x[0]):
        prio, src, var, w, b, res, dt, ev, pgn = rec
        norm = normalize_movetext(pgn)
        if len(norm) < 10:
            continue
        h = hashlib.sha256(norm.encode()).hexdigest()[:16]
        if h in unique:
            prev_ok, prev_err, prev_st, prev_nt, prev_nb, prev_rec = unique[h]
            # Skip re-parsing if previous already succeeded and already has a decisive result
            if prev_ok and prev_rec[5] in ("1-0", "0-1", "1/2-1/2"):
                continue
        ok, err, st, n_turns, n_boards = inspect_ftxi(pgn)
        if h not in unique:
            unique[h] = (ok, err, st, n_turns, n_boards, rec)
        else:
            prev_ok, prev_err, prev_st, prev_nt, prev_nb, prev_rec = unique[h]
            if (not prev_ok and ok) or (prev_ok == ok and prev_rec[5] not in ("1-0", "0-1", "1/2-1/2") and res in ("1-0", "0-1", "1/2-1/2")):
                unique[h] = (ok, err, st, n_turns, n_boards, rec)

    var_counts = Counter()
    src_counts = Counter()
    stratum_counts = Counter()
    res_counts = Counter()
    status_counts = Counter()
    tc_counts = Counter()
    fail_counts = Counter()
    ok_total = 0
    fail_total = 0

    with (OUT_DIR / "manifest.csv").open("w", newline="", encoding="utf-8") as f:
        wr = csv.writer(f)
        wr.writerow([
            "game_id", "hash", "parse_ok", "corpus_stratum", "source", "variant",
            "white", "black", "result", "ftxi_status", "decisive_result",
            "date", "event", "init_clock_min", "time_control_bucket",
            "n_turns", "final_boards", "file",
        ])
        for i, (h, (ok, err, st, n_turns, n_boards, rec)) in enumerate(
            sorted(unique.items(), key=lambda kv: (kv[1][5][0], kv[1][5][1])), start=1
        ):
            prio, src, var, w, b, res, dt, ev, pgn = rec
            stratum = "mauer01_archive" if src.startswith("mauer01_t0:") else "community"
            dec_res = reconcile_result(res, st) if ok else "unknown"
            c_min, tc_bucket = extract_clock_info(pgn)
            gid = f"hc_{i:04d}"
            rel = f"pgn/{gid}.5dpgn"
            (OUT_DIR / rel).write_text(pgn, encoding="utf-8")
            wr.writerow([
                gid, h, int(ok), stratum, src, var,
                w, b, res, st, dec_res,
                dt, ev, c_min, tc_bucket,
                n_turns, n_boards, rel,
            ])
            if ok:
                ok_total += 1
                var_counts[var] += 1
                src_counts[src.split(":")[0]] += 1
                stratum_counts[stratum] += 1
                res_counts[dec_res] += 1
                status_counts[st] += 1
                tc_counts[tc_bucket] += 1
            else:
                fail_total += 1
                fail_counts[src.split(":")[0]] += 1

    print("=== UNIFIED VERIFIED HUMAN CORPUS (data/human_corpus/) ===")
    print(f"  Unique deduplicated games : {len(unique)}")
    print(f"  ftxi parse OK             : {ok_total}")
    print(f"  ftxi parse FAIL           : {fail_total} ({dict(fail_counts)})")
    print(f"  By stratum (parse OK)     : {dict(stratum_counts)}")
    print(f"  By variant (parse OK)     : {dict(var_counts)}")
    print(f"  By source  (parse OK)     : {dict(src_counts)}")
    print(f"  By decisive result (OK)   : {dict(res_counts)}")
    print(f"  By ftxi end status (OK)   : {dict(status_counts)}")
    print(f"  By time control (OK)      : {dict(tc_counts)}")


if __name__ == "__main__":
    main()
