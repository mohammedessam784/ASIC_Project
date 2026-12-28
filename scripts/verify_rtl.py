#!/usr/bin/env python3
"""Automated comparison of QuestaSim RTL dump against MATLAB golden .hex files."""

import argparse
import datetime
import re
import sys
from collections import OrderedDict
from pathlib import Path

HDR_DATA = 0x7EB


def norm_hex(token: str, width: int) -> str:
    """Zero-pad valid hex tokens; preserve X/Z tokens so mismatches print clearly."""
    token = token.strip().upper()
    if re.fullmatch(r"[0-9A-F]+", token):
        return token.zfill(width)
    return token


def read_nonempty_lines(path: Path) -> list[str]:
    if not path.is_file():
        raise FileNotFoundError(f"Missing file: {path}")
    return [line.strip() for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]


def decode_err_bits(mask_hex: str) -> str:
    """Decode a 15-bit hex error mask into Hamming(15,11) bit names matching TX/RX RTL."""
    if not re.fullmatch(r"[0-9A-F]+", mask_hex):
        return f"invalid({mask_hex})"
    val = int(mask_hex, 16)
    if val == 0:
        return "none"
    bits: list[str] = []
    for b in range(15):
        if (val >> b) & 1:
            bits.append(f"P{b}(b{b})" if b < 4 else f"D{b - 4}(b{b})")
    return f"{len(bits)}b[{','.join(bits)}]"


def popcount_hex(mask_hex: str) -> int:
    if not re.fullmatch(r"[0-9A-F]+", mask_hex):
        return -1
    return bin(int(mask_hex, 16)).count("1")


def classify_scenario(pld_hex: str, h_err_hex: str, p_err_hex: str) -> str:
    """Map scenario parameters to a human-readable category matching the test plan."""
    pld_val = int(pld_hex, 16) if re.fullmatch(r"[0-9A-F]+", pld_hex) else -1
    h_cnt = popcount_hex(h_err_hex)
    p_cnt = popcount_hex(p_err_hex)

    if h_cnt == 0 and p_cnt == 0:
        if pld_val == HDR_DATA:
            return "Payload==Header (7EB)"
        if pld_val == 0x000:
            return "Clean (all-zero)"
        if pld_val == 0x7FF:
            return "Clean (all-ones)"
        return "Clean packet"
    if h_cnt == 1 and p_cnt == 0:
        return "1-bit HDR err (pld=7EB)" if pld_val == HDR_DATA else "1-bit HDR err"
    if h_cnt == 0 and p_cnt == 1:
        return "1-bit PLD err"
    if h_cnt == 2 and p_cnt == 0:
        return "2-bit HDR err"
    if h_cnt == 0 and p_cnt == 2:
        return "2-bit PLD err"
    return f"Compound ({h_cnt}bH/{p_cnt}bP)"


def summary_bucket(pld_hex: str, h_err_hex: str, p_err_hex: str) -> str:
    """Coarser bucket used for the per-category tally."""
    pld_val = int(pld_hex, 16) if re.fullmatch(r"[0-9A-F]+", pld_hex) else -1
    h_cnt = popcount_hex(h_err_hex)
    p_cnt = popcount_hex(p_err_hex)

    if h_cnt == 0 and p_cnt == 0:
        return "Payload == Header (7EB)" if pld_val == HDR_DATA else "Normal clean packet"
    if h_cnt == 1 and p_cnt == 0:
        return "1-bit error in header"
    if h_cnt == 0 and p_cnt == 1:
        return "1-bit error in payload"
    if h_cnt == 2 and p_cnt == 0:
        return "2-bit error in header"
    if h_cnt == 0 and p_cnt == 2:
        return "2-bit error in payload"
    return "Other / compound error"


def check_sim_log(log_path: Path) -> tuple[list[str], list[str]]:
    """Parse QuestaSim's sim.log thoroughly and return (summary_lines, issues)."""
    if not log_path.is_file():
        return [], [f"Missing simulation log: {log_path}"]

    text = log_path.read_text(encoding="utf-8", errors="replace")
    lines = text.splitlines()
    issues: list[str] = []
    details: list[str] = []

    # Per-phase summaries: [time] [PHASE] PHASE SUMMARY: tests=N, passed=P, failed=F (cum. proto_errors=S)
    phase_pat = re.compile(
        r"\[(?P<phase>\w+)\]\s+PHASE SUMMARY:\s+"
        r"tests=(?P<tests>\d+),\s+passed=(?P<passed>\d+),\s+failed=(?P<failed>\d+)"
        r"(?:\s+\(cum\.\s+proto_errors=(?P<sva>\d+)\))?"
    )
    phase_matches = [m.groupdict() for line in lines if (m := phase_pat.search(line))]
    if phase_matches:
        for pm in phase_matches:
            t, p, f = int(pm["tests"]), int(pm["passed"]), int(pm["failed"])
            details.append(f"  Phase {pm['phase']:<9}: {p:>3} / {t:<3} passed (failed={f})")
            if t == 0:
                issues.append(f"Phase {pm['phase']} executed 0 checks")
            if f != 0 or p != t:
                issues.append(f"Phase {pm['phase']} had failures (passed={p}, tests={t}, failed={f})")
    else:
        issues.append("No per-phase summary lines found in sim.log")

    # Final simulation totals
    def extract_int(label: str) -> int | None:
        m = re.search(rf"{re.escape(label)}\s*:\s*(\d+)", text)
        return int(m.group(1)) if m else None

    total_exec = extract_int("Total checks executed")
    total_pass = extract_int("Total checks passed")
    total_fail = extract_int("Total checks failed")
    sva_errors = extract_int("Protocol SVA errors")

    if total_exec is None or total_pass is None or total_fail is None:
        issues.append("Missing final check totals in sim.log")
    else:
        details.append(
            f"  Total checks   : {total_pass} / {total_exec} passed (failed={total_fail})"
        )
        if total_exec == 0:
            issues.append("Total checks executed is 0")
        if total_fail != 0 or total_pass != total_exec:
            issues.append(
                f"Final check mismatch (passed={total_pass}, executed={total_exec}, failed={total_fail})"
            )

    if sva_errors is None:
        issues.append("Missing Protocol SVA errors count in sim.log")
    else:
        details.append(f"  SVA errors     : {sva_errors}")
        if sva_errors != 0:
            issues.append(f"Non-zero Protocol SVA errors: {sva_errors}")

    overall_ok = "OVERALL STATUS: PASS" in text
    details.append(f"  Overall banner : {'PASS' if overall_ok else 'MISSING/FAIL'}")
    if not overall_ok:
        issues.append("OVERALL STATUS: PASS banner not found in sim.log")

    fatal_lines = [
        line for line in lines
        if re.search(r"^(#\s*)?\*\*\s*(Error|Fatal):", line)
    ]
    warn_lines = [
        line for line in lines
        if re.search(r"^(#\s*)?\*\*\s*Warning:", line)
    ]
    details.append(f"  Tool messages  : {len(fatal_lines)} Error/Fatal, {len(warn_lines)} Warning")
    if fatal_lines:
        issues.append(
            f"Found {len(fatal_lines)} QuestaSim Error/Fatal line(s) (first: {fatal_lines[0]})"
        )

    return details, issues


def parse_cov_report(cov_path: Path) -> list[str]:
    """Summarize QuestaSim vcover -details report totals across all instances."""
    if not cov_path.is_file():
        return [f"  Coverage report not found: {cov_path}"]

    text = cov_path.read_text(encoding="utf-8", errors="replace")
    lines = text.splitlines()

    metric_order = [
        "Branches",
        "Conditions",
        "Expressions",
        "FSM States",
        "FSM Transitions",
        "Statements",
        "Toggles",
    ]
    totals: dict[str, list[int]] = {m: [0, 0, 0] for m in metric_order}
    metric_pat = re.compile(
        r"^ {4}(Branches|Conditions|Expressions|FSM States|FSM Transitions|Statements|Toggles)"
        r"\s+(\d+)\s+(\d+)\s+(\d+)\s+[\d.]+%"
    )
    for line in lines:
        m = metric_pat.match(line)
        if m:
            name = m.group(1)
            totals[name][0] += int(m.group(2))
            totals[name][1] += int(m.group(3))
            totals[name][2] += int(m.group(4))

    out = [
        f"  {'Metric':<18} {'Bins':>6} {'Hits':>6} {'Misses':>6} {'Coverage':>9}",
        f"  {'-' * 18} {'-' * 6} {'-' * 6} {'-' * 6} {'-' * 9}",
    ]

    # Assertions from ASSERTION RESULTS section (counts failure counts per assertion)
    in_assert_results = False
    assert_total = 0
    assert_failed = 0
    assert_fail_pat = re.compile(r"\.\./\S+\(\d+\)\s+(\d+)\s+\d+\s+\d+\s+\d+\s+\d+")
    for line in lines:
        if "ASSERTION RESULTS:" in line:
            in_assert_results = True
            continue
        if in_assert_results:
            if line.startswith("Total Coverage By Instance"):
                break
            m = assert_fail_pat.search(line)
            if m:
                assert_total += 1
                if int(m.group(1)) != 0:
                    assert_failed += 1

    if assert_total > 0:
        a_hits = assert_total - assert_failed
        a_pct = (a_hits / assert_total) * 100.0
        out.append(f"  {'Assertions':<18} {assert_total:>6} {a_hits:>6} {assert_failed:>6} {a_pct:>8.2f}%")

    for name in metric_order:
        bins, hits, misses = totals[name]
        if bins > 0:
            pct = (hits / bins) * 100.0
            label = "Toggles*" if name == "Toggles" else name
            out.append(f"  {label:<18} {bins:>6} {hits:>6} {misses:>6} {pct:>8.2f}%")

    if totals["Toggles"][0] > 0:
        out.append("  *Sum of per-instance toggle bins (TX0, RX0, Transceiver wrapper).")

    m_tot = re.search(r"Total Coverage By Instance.*:\s*([\d.]+%)", text)
    if m_tot:
        out.append(f"  {'-' * 49}")
        out.append(f"  Total coverage (filtered view): {m_tot.group(1)}")

    return out


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Verify RTL dump and sim.log against MATLAB golden vectors (always verbose)."
    )
    parser.add_argument("--tx-golden",  default="tb/vectors/tx_golden.hex")
    parser.add_argument("--expected",   default="tb/vectors/top_scenarios.hex")
    parser.add_argument("--dump",       default="sim/rtl_top_dump.hex")
    parser.add_argument("--log",        default="sim/sim.log")
    parser.add_argument("--report",     default="reports/matlab_rtl_check.txt")
    parser.add_argument("--cov-report", default=None)
    args = parser.parse_args()

    tx_golden_lines = read_nonempty_lines(Path(args.tx_golden))
    if len(tx_golden_lines) != 2048:
        print(f"ERROR: Expected 2048 rows in {args.tx_golden}, got {len(tx_golden_lines)}")
        return 1
    tx_golden = [norm_hex(tok, 4) for tok in tx_golden_lines]
    hdr_word = tx_golden[HDR_DATA]

    exp_rows = [line.split() for line in read_nonempty_lines(Path(args.expected))]
    got_rows = [line.split() for line in read_nonempty_lines(Path(args.dump))]

    if not exp_rows or len(exp_rows) != len(got_rows):
        print(
            f"ERROR: Row count mismatch: RTL dump has {len(got_rows)}, "
            f"MATLAB expects {len(exp_rows)}"
        )
        return 1

    timestamp = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    lines_out = [
        "==================================================================================================",
        "           MATLAB Golden (.hex) vs. RTL Automated Verification Report",
        "==================================================================================================",
        f"Generated : {timestamp}",
        f"Golden    : {args.tx_golden}, {args.expected}",
        f"RTL dump  : {args.dump}",
        f"Sim log   : {args.log}",
    ]
    if args.cov_report:
        lines_out.append(f"Coverage  : {args.cov_report}")

    sep = "-" * 108
    lines_out.extend([
        "",
        "1. SCENARIO-BY-SCENARIO COMPARISON (MATLAB vs. RTL)",
        sep,
        f"{'Row':<3} {'Res':<4} {'Case':<23} {'PLD':<3} {'HDR Mask (Bits)':<24} "
        f"{'PLD Mask (Bits)':<25} {'TX0/TX1':<9} {'W0':<3} {'W1':<3} {'RXD':<3}",
        sep,
    ])

    bucket_order = [
        "Normal clean packet",
        "1-bit error in header",
        "1-bit error in payload",
        "2-bit error in header",
        "2-bit error in payload",
        "Payload == Header (7EB)",
    ]
    buckets: OrderedDict[str, list[int]] = OrderedDict((k, [0, 0]) for k in bucket_order)

    mismatches = 0
    for idx, (e, g) in enumerate(zip(exp_rows, got_rows), start=1):
        if len(e) != 6 or len(g) != 10:
            mismatches += 1
            lines_out.append(
                f"{idx:02d}  FAIL unexpected column count (exp={len(e)}, got={len(g)})"
            )
            continue

        e_pld, e_herr, e_perr = norm_hex(e[0], 3), norm_hex(e[1], 4), norm_hex(e[2], 4)
        exp_he, exp_pe = int(e[3]), int(e[4])
        exp_d = norm_hex(e[5], 3)
        exp_tx0 = hdr_word
        exp_tx1 = tx_golden[int(e_pld, 16)]

        if exp_he == 1:
            exp_w0v, exp_w0e = "0", "1"
            exp_w1v, exp_w1e, exp_d = "0", "0", "000"
        elif exp_pe == 1:
            exp_w0v, exp_w0e = "1", "0"
            exp_w1v, exp_w1e, exp_d = "0", "1", "000"
        else:
            exp_w0v, exp_w0e = "1", "0"
            exp_w1v, exp_w1e = "1", "0"

        g_pld, g_herr, g_perr = norm_hex(g[0], 3), norm_hex(g[1], 4), norm_hex(g[2], 4)
        got_tx0, got_tx1 = norm_hex(g[3], 4), norm_hex(g[4], 4)
        got_w0v, got_w0e = g[5].lower(), g[6].lower()
        got_w1v, got_w1e = g[7].lower(), g[8].lower()
        got_d = norm_hex(g[9], 3)

        ok = (
            (g_pld, g_herr, g_perr) == (e_pld, e_herr, e_perr)
            and (got_tx0, got_tx1) == (exp_tx0, exp_tx1)
            and (got_w0v, got_w0e) == (exp_w0v, exp_w0e)
            and (got_w1v, got_w1e) == (exp_w1v, exp_w1e)
            and got_d == exp_d
        )

        case_lbl = classify_scenario(e_pld, e_herr, e_perr)
        bkey = summary_bucket(e_pld, e_herr, e_perr)
        if bkey not in buckets:
            buckets[bkey] = [0, 0]
        buckets[bkey][1] += 1
        if ok:
            buckets[bkey][0] += 1
        else:
            mismatches += 1

        h_desc = f"{e_herr}:{decode_err_bits(e_herr)}" if e_herr != "0000" else "0000 (none)"
        p_desc = f"{e_perr}:{decode_err_bits(e_perr)}" if e_perr != "0000" else "0000 (none)"
        lines_out.append(
            f"{idx:02d}  {'PASS' if ok else 'FAIL'} {case_lbl:<23} {e_pld:<3} {h_desc:<24} "
            f"{p_desc:<25} {got_tx0}/{got_tx1} {got_w0v}/{got_w0e} {got_w1v}/{got_w1e} {got_d}"
        )
        if not ok:
            lines_out.append(
                f"    -> MISMATCH GOT(pld={g_pld} h={g_herr} p={g_perr} tx={got_tx0}/{got_tx1} "
                f"w0={got_w0v}/{got_w0e} w1={got_w1v}/{got_w1e} d={got_d}) "
                f"EXP(pld={e_pld} h={e_herr} p={e_perr} tx={exp_tx0}/{exp_tx1} "
                f"w0={exp_w0v}/{exp_w0e} w1={exp_w1v}/{exp_w1e} d={exp_d})"
            )

    lines_out.extend([
        "",
        "2. COVERAGE BY REQUIRED SCENARIO CATEGORY",
        "--------------------------------------------------------------------------------------------------",
    ])
    for bkey, (passed_cnt, total_cnt) in buckets.items():
        if total_cnt > 0:
            lines_out.append(f"  {bkey:<26}: {passed_cnt:>2} / {total_cnt:<2} matched")

    log_details, log_issues = check_sim_log(Path(args.log))
    lines_out.extend([
        "",
        "3. QUESTASIM LOG & SVA CHECKS",
        "--------------------------------------------------------------------------------------------------",
        *log_details,
    ])
    if log_issues:
        lines_out.append("  Issues:")
        lines_out.extend(f"    - {issue}" for issue in log_issues)

    sec_num = 4
    if args.cov_report:
        lines_out.extend([
            "",
            f"{sec_num}. CODE / FSM / ASSERTION COVERAGE SUMMARY",
            "--------------------------------------------------------------------------------------------------",
            *parse_cov_report(Path(args.cov_report)),
        ])
        sec_num += 1

    matched = len(exp_rows) - mismatches
    passed = (mismatches == 0) and not log_issues
    lines_out.extend([
        "",
        "==================================================================================================",
        f"  MATLAB <-> RTL Scenarios : {matched} / {len(exp_rows)} matched ({mismatches} mismatches)",
        f"  Simulation Log Checks    : {'PASS' if not log_issues else f'FAIL ({len(log_issues)} issue(s))'}",
        f"  OVERALL STATUS           : {'PASS' if passed else 'FAIL'}",
        "==================================================================================================",
    ])

    report_text = "\n".join(lines_out) + "\n"
    report_path = Path(args.report)
    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text(report_text, encoding="utf-8")

    # Always print the full report to stdout (sole behavior)
    print(report_text, end="")
    print(f"Report saved to: {report_path}")
    return 0 if passed else 1


if __name__ == "__main__":
    sys.exit(main())
