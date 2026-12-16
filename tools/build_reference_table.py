#!/usr/bin/env python3
"""Builds assets/reference_table.json: the table the feedback engine's lengthening (madd),
gemination (shadda) and qalqalah checks read, with the dataset's rule citations.

The table joins the Quran Lab quran-tajweed-phonetics dataset to TajweedFormer V4's tj3 units
with the same phone walk as quran-g2p's tokenlayer_tj3.phones_to_tj3_units([[p] for p in phones]):
one unit per phone, except a short vowel followed by its madd letter, which is one long-vowel
unit, and one word bar '|' between words. Unit indexes below count the units WITHOUT the word
bars, as the engine vectors do.

Per ayah (key "surah:ayah"):
  t: the ayah's Uthmani text from the dataset (to show on the screen)
  m: lengthening entries  [unit, class, scoring, rule, aared_rule]
       class / scoring: as engine.md step 11 reads the dataset (lazim / muttasil / free / fixed2;
       scoring = the phone's length.scoring)
       rule: the dataset rule id the citation shows for that entry (engine.md "Where the books
       state the rule"); aared_rule: R189_AARED when the phone carries it, else null
  g: geminate letters     [unit, rule]  (rule null at the 338 noon-sakinah + ra/lam places)
  q: qalqalah letters     [unit, rule]

rules: for every rule id kept, its names from rulings.jsonl and its first acceptable row from
rule_citations.jsonl (status quoted / bayt / on_cited_page / located, in the order of n).

Usage:
  python tools/build_reference_table.py --dataset <dir> --out assets/reference_table.json

The dataset directory holds quran_phonetics.jsonl, rule_citations.jsonl and rulings.jsonl from
https://huggingface.co/datasets/Quran-Lab/quran-tajweed-phonetics. The 150 MB dataset itself is
not part of the project; only the built table is.
"""
from __future__ import annotations

import argparse
import json
import os
import sys
import time

WORD = "|"
BLANK = "<blk>"
FOREIGN = "<foreign>"
NOON = "\u0646"
MADD_LONG = {"alef_madd": "aa", "waw_madd": "uu", "yeh_madd": "ii", "alef_imala": "aa"}
SHORT_VOWEL = {"fatha": "a", "kasra": "i", "damma": "u", "fatha_imala": "a", "damma_mukhtalasa": "u"}
LONG_TOKENS = {"aa", "ii", "uu"}
CONSONANTS = {
    "hamza", "beh", "teh", "theh", "jeem", "hah", "khah", "dal", "thal", "reh", "zain", "seen",
    "sheen", "sad", "dad", "tah", "zah", "ain", "ghain", "feh", "qaf", "kaf", "lam", "meem",
    "noon", "heh", "waw", "yeh", "noon_mukhfah", "meem_mukhfah", "hamza_musahhala",
}

# engine.md step 11 classes and "Where the books state the rule":
# lazım: rule starts with R187, R188 or R011_MUQATTAAT; muttasil: R185_MUTTASIL;
# free: R186_MUNFASIL, R189_AARED or R184_SILAH_KUBRA; else fixed2.
LAZIM_PREFIXES = ("R187", "R188", "R011_MUQATTAAT")
MUTTASIL_PREFIX = "R185_MUTTASIL"
FREE_PREFIXES = ("R186_MUNFASIL", "R189_AARED", "R184_SILAH_KUBRA")
MADD_FIXED_RULES = ("R181_BADAL", "R121_MADD_EWAD", "R180_PAUSAL_GLIDE")
MADD_TABEEI = "R180_TABEEI"

SHADDA_RULES = (
    "R141_IDGHAM_GHUNNA",
    "R141_IDGHAM_GHUNNA_NAQIS",
    "R142_IDGHAM_BILA_GHUNNA",
    "R160_MUTAMATHILAYN",
    "R170_GHUNNA_MUSHADDADAH",
    "R133_R160_IDGHAM_KAMIL",
)
QALQALAH_RULES = ("R200_QALQALAH_SUGHRA", "R201_QALQALAH_KUBRA", "R202_QALQALAH_AKBAR")
ACCEPTABLE_STATUS = {"quoted", "bayt", "on_cited_page", "located"}
ROW_KEYS = (
    "rule_id", "n", "cited", "status", "work", "work_ar", "author", "edition", "volume",
    "page", "bayt", "url", "excerpt", "remark",
)


def base_rules(phone: dict) -> list[str]:
    return [r for r in (phone.get("rules") or []) if r != "EMIT"]


def walk_units(phones: list[dict]):
    """Returns (path_len, unit_of_phone, units_with_bars).

    Mirrors tokenlayer_tj3.phones_to_tj3_units([[p] for p in phones]) with word boundaries on:
    `first[k]` there is the index in the token stream including '|'; `unit_of_phone[k]` is the
    same phone's unit index WITHOUT word bars (the index engine vectors use for lengthening
    and geminate).
    """
    out: list[str] = []
    first: list[int] = []
    prev_word = None
    for p in phones:
        w = p.get("word_index")
        if prev_word is not None and w != prev_word and out and out[-1] != WORD:
            out.append(WORD)
        base = p.get("base")
        if base in MADD_LONG:
            long = MADD_LONG[base]
            if out and out[-1] in SHORT_VOWEL.values():
                out[-1] = long
            else:
                out.append(long)
        elif base in SHORT_VOWEL:
            out.append(SHORT_VOWEL[base])
        elif base in CONSONANTS:
            out.append("C")
        elif base == FOREIGN:
            if not out or out[-1] != FOREIGN:
                out.append(FOREIGN)
        else:
            raise ValueError(f"no tj3 sound for phone base {base!r}")
        first.append(len(out) - 1)
        prev_word = w
    path_of_token: list[int] = []
    path_len = 0
    for t in out:
        if t == WORD:
            path_of_token.append(-1)
        else:
            path_of_token.append(path_len)
            path_len += 1
    unit_of_phone = [path_of_token[i] for i in first]
    return path_len, unit_of_phone, out


BASE_TOKEN_ID = {
    "hamza": 2, "beh": 3, "teh": 4, "theh": 5, "jeem": 6, "hah": 7, "khah": 8, "dal": 9,
    "thal": 10, "reh": 11, "zain": 12, "seen": 13, "sheen": 14, "sad": 15, "dad": 16,
    "tah": 17, "zah": 18, "ain": 19, "ghain": 20, "feh": 21, "qaf": 22, "kaf": 23,
    "lam": 24, "meem": 25, "noon": 26, "heh": 27, "waw": 28, "yeh": 29,
    "noon_mukhfah": 30, "meem_mukhfah": 25, "hamza_musahhala": 2,
    "fatha": 31, "fatha_imala": 31, "kasra": 32, "damma": 33, "damma_mukhtalasa": 33,
    "alef_madd": 34, "alef_imala": 34, "yeh_madd": 35, "waw_madd": 36, FOREIGN: 37,
}


def unit_ids_with_bars(phones: list[dict]) -> list[int]:
    """The ayah's expected unit ids with the word bar (1) between words: the tj3 tokens."""
    out: list[int] = []
    prev_word = None
    for p in phones:
        w = p.get("word_index")
        if prev_word is not None and w != prev_word and out and out[-1] != 1:
            out.append(1)
        base = p.get("base")
        tid = BASE_TOKEN_ID[base]
        if base in MADD_LONG and out and out[-1] in (31, 32, 33):
            out[-1] = tid
        else:
            out.append(tid)
        prev_word = w
    return out


def madd_class_and_rule(rules: list[str]) -> tuple[str, str | None]:
    """The engine's class for a long vowel and the rule id the citation shows, per engine.md."""
    for prefix in LAZIM_PREFIXES:
        for r in rules:
            if r.startswith(prefix):
                return "lazim", r
    for r in rules:
        if r.startswith(MUTTASIL_PREFIX):
            return "muttasil", r
    for prefix in FREE_PREFIXES:
        for r in rules:
            if r.startswith(prefix):
                return "free", r
    for r in MADD_FIXED_RULES:
        if r in rules:
            return "fixed2", r
    return "fixed2", MADD_TABEEI


def written_last_letter(word: str) -> str:
    letters = [ch for ch in word if "\u0621" <= ch <= "\u064a"]
    return letters[-1] if letters else ""


def example_web_url(surah: int, ayah: int) -> str:
    return f"quran:{surah}:{ayah}"


def build_table(dataset: str, out_path: str, vectors_path: str | None) -> None:
    rulings: dict[str, dict] = {}
    with open(os.path.join(dataset, "rulings.jsonl"), encoding="utf-8") as f:
        for line in f:
            if line.strip():
                r = json.loads(line)
                rulings[r["rule_id"]] = r

    rows_by_rule: dict[str, list[dict]] = {}
    with open(os.path.join(dataset, "rule_citations.jsonl"), encoding="utf-8") as f:
        for line in f:
            if line.strip():
                r = json.loads(line)
                rows_by_rule.setdefault(r["rule_id"], []).append(r)

    citation_cache: dict[str, dict | None] = {}

    def citation_of(rule_id: str) -> dict | None:
        if rule_id in citation_cache:
            return citation_cache[rule_id]
        rows = sorted(rows_by_rule.get(rule_id, []), key=lambda r: r.get("n", 0))
        picked = None
        for row in rows:
            if row.get("status") in ACCEPTABLE_STATUS:
                keep = {k: row[k] for k in ROW_KEYS if k in row}
                if "remark" in keep:
                    keep.pop("excerpt", None)
                picked = keep
                break
        citation_cache[rule_id] = picked
        return picked

    # Optional: validate the join against published engine vectors' inputs for their ayat.
    want_inputs: dict[tuple[int, int], dict] = {}
    if vectors_path:
        with open(vectors_path, encoding="utf-8") as f:
            vec = json.load(f)
        for case in vec.get("cases", []):
            key = tuple(case["ayah"])
            inp = case.get("input")
            if not inp or case.get("kind") != "clean":
                continue
            want_inputs.setdefault(key, inp)

    ayat: dict[str, dict] = {}
    used_rules: set[str] = set()
    checks = {k: 0 for k in ("madd", "geminate", "qalqalah", "noon_merged", "aared_at_stop_possible")}
    t0 = time.time()
    n_rows = 0
    with open(os.path.join(dataset, "quran_phonetics.jsonl"), encoding="utf-8") as f:
        for line in f:
            if not line.strip():
                continue
            row = json.loads(line)
            n_rows += 1
            surah, ayah = row["surah"], row["ayah"]
            phones = row["phones"]
            path_len, unit_of_phone, stream = walk_units(phones)
            words_text = row.get("text", "").split()

            by_word: dict[int, list[dict]] = {}
            for p in phones:
                by_word.setdefault(p.get("word_index"), []).append(p)
            # word_index counts phonetic words: one per written word, except in the 27 ayat
            # whose opening letters are spelled out, where the first written word is several
            # phonetic words (extra tells how many extra).
            extra = len(by_word) - len(words_text)

            m: list[list] = []
            for k, p in enumerate(phones):
                if p.get("kind") != "madd" or p.get("length") is None:
                    continue
                unit = unit_of_phone[k]
                if unit < 0:
                    continue
                rules = base_rules(p)
                cls, rule = madd_class_and_rule(rules)
                aared_rule = "R189_AARED" if "R189_AARED" in rules else None
                scoring = [int(x) for x in p["length"].get("scoring", [])]
                m.append([unit, cls, scoring, rule, aared_rule])
                used_rules.add(rule)
                if aared_rule:
                    used_rules.add(aared_rule)
                checks["madd"] += 1

            g: list[list] = []
            for k, p in enumerate(phones):
                if not p.get("geminated"):
                    continue
                unit = unit_of_phone[k]
                if unit < 0:
                    continue
                w = p.get("word_index")
                rules = base_rules(p)
                base = p.get("base")
                # The 338 noon-sakinah + ra/lam places: a geminate ra or lam that starts its word,
                # after a written word that ends in noon with no noon among its phones.
                noon_before = False
                starts_word = k == 0 or phones[k - 1].get("word_index") != w
                if starts_word and base in ("reh", "lam") and w is not None:
                    wi = 0 if w <= extra else w - extra
                    if wi > 0 and wi - 1 < len(words_text):
                        prev_text = words_text[wi - 1]
                        if written_last_letter(prev_text) == NOON:
                            if wi - 1 == 0 and extra > 0:
                                prev_phones = [pp for kk in range(0, extra + 1) for pp in by_word.get(kk, [])]
                            else:
                                prev_phones = by_word.get(wi - 1 + extra, [])
                            if not any(pp.get("base") == "noon" for pp in prev_phones):
                                noon_before = True
                if noon_before:
                    rule = None
                    checks["noon_merged"] += 1
                else:
                    rule = next((r for r in SHADDA_RULES if r in rules), None)
                g.append([unit, rule])
                if rule:
                    used_rules.add(rule)
                checks["geminate"] += 1

            q: list[list] = []
            for k, p in enumerate(phones):
                unit = unit_of_phone[k]
                if unit < 0:
                    continue
                rules = base_rules(p)
                rule = next((r for r in QALQALAH_RULES if r in rules), None)
                if rule:
                    q.append([unit, rule])
                    used_rules.add(rule)
                    checks["qalqalah"] += 1

            key = f"{surah}:{ayah}"
            entry: dict[str, object] = {"t": row.get("text", "")}
            if m:
                entry["m"] = m
            if g:
                entry["g"] = g
            if q:
                entry["q"] = q
            ayat[key] = entry

            if (surah, ayah) in want_inputs:
                inp = want_inputs[(surah, ayah)]
                # The vectors call the ayah's expected units and lengthening/geminate entries
                # by position in the units without the word bars; compare those.
                vec_units = inp["units"]
                our_ids = unit_ids_with_bars(phones)
                if our_ids != vec_units:
                    for i, (a, b) in enumerate(zip(our_ids, vec_units)):
                        if a != b:
                            raise SystemExit(
                                f"units mismatch at {key} index {i}: ours {a} vs vector {b}"
                            )
                    raise SystemExit(
                        f"units mismatch at {key}: length {len(our_ids)} vs vector {len(vec_units)}"
                    )
                vec_m = [
                    [e["unit"], e["class"], [int(x) for x in e["scoring"]]]
                    for e in inp.get("lengthening", [])
                ]
                our_m = [[e[0], e[1], e[2]] for e in m]
                if vec_m != our_m:
                    raise SystemExit(f"lengthening mismatch at {key}: ours {our_m} vs vector {vec_m}")
                vec_g = list(inp.get("geminate", []))
                our_g = [e[0] for e in g]
                if vec_g != our_g:
                    raise SystemExit(f"geminate mismatch at {key}: ours {our_g} vs vector {vec_g}")
                print(f"  join checked against vectors for {key}: {len(m)} madd, {len(g)} geminate")
                # show qalqalah units for info
                print(f"    qalqalah entries: {q}")

    rules_out = {}
    for rule_id in sorted(used_rules):
        r = rulings.get(rule_id, {})
        rules_out[rule_id] = {
            "name_ar": r.get("name_ar"),
            "name_en": r.get("name_en"),
            "row": citation_of(rule_id),
        }

    table = {"version": 1, "ayat": ayat, "rules": rules_out}
    os.makedirs(os.path.dirname(os.path.abspath(out_path)), exist_ok=True)
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(table, f, ensure_ascii=False, separators=(",", ":"))
        f.write("\n")
    size = os.path.getsize(out_path)
    print(
        f"wrote {out_path}: {n_rows} ayat, {checks['madd']} madd, {checks['geminate']} geminate "
        f"({checks['noon_merged']} noon+ra/lam with no citation), {checks['qalqalah']} qalqalah, "
        f"{len(rules_out)} rules, {size} bytes, {time.time() - t0:.1f}s"
    )
    missing_names = [r for r, v in rules_out.items() if not v.get("name_ar") and not v.get("name_en")]
    if missing_names:
        print("rules with no name in rulings.jsonl:", missing_names)
    no_row = [r for r, v in rules_out.items() if v.get("row") is None]
    if no_row:
        print("rules with no acceptable citation row (name alone):", no_row)
    print("rule ids kept:", sorted(rules_out))


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--dataset", default=os.environ.get("QURANLAB_DATASET", ""))
    ap.add_argument("--out", default="assets/reference_table.json")
    ap.add_argument("--vectors", default="")
    args = ap.parse_args()
    if not args.dataset:
        sys.exit("pass --dataset <folder with quran_phonetics.jsonl, rule_citations.jsonl, rulings.jsonl>")
    build_table(args.dataset, args.out, args.vectors or None)
