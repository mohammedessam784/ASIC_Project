# Hamming (15,11) Transceiver: RTL to GDSII

A complete ASIC flow for a Hamming (15,11) transmitter/receiver, from a MATLAB golden model to a signed-off layout on **Nangate 45 nm / FreePDK45**.

> Course project for **ECE413s ASIC Design and Automation**, Faculty of Engineering, Ain Shams University. Supervised by Dr. Ahmed Hamza.
>
> 📄 Full report: [`report/`](report/)

<p align="center"><img src="docs/images/architecture.png" width="750"></p>

---

## Results at a glance

| | Pre-layout (synthesis) | Post-layout (signoff) |
|---|---|---|
| **Clock** | 1.76 ns / 568 MHz | 1.76 ns / 568 MHz |
| **Setup slack** | 0.00 ns (SS) | **+0.01 ns** (SS), +0.76 (TT), +0.88 (FF) |
| **Hold slack** | −0.06 ns (FF, ideal clock) | **+0.01 ns** (FF), all corners met |
| **Power** | 76.2 µW (SS) | 100.6 µW (SS), 139.7 (TT), 196.9 (FF) |
| **Area** | 213.6 µm² cells | 731.4 µm² die, 0.835 utilization |
| **Checks** | Formality ✅, GLS 352/352 ✅ | DRC 0 ✅, LVS clean ✅ |

---

## Flow

```mermaid
flowchart LR
    A[MATLAB<br>golden model] --> B[RTL<br>SystemVerilog]
    B --> C[Simulation<br>QuestaSim + SVA]
    A -. vectors .-> C
    B --> D[Synthesis<br>Design Compiler]
    D --> E[Formality]
    D --> F[GLS + SDF]
    D --> G[STA 5 corners<br>PrimeTime]
    D --> H[P&R<br>ICC2]
    H --> I[Signoff<br>PrimeTime + SPEF]
    I --> J((GDSII))
```

| Step | Tool | Folder | Run |
|---|---|---|---|
| Golden model | MATLAB | `matlab/` | `scripts/run_verify.ps1 -RunMatlab` |
| RTL simulation | QuestaSim | `rtl/`, `tb/`, `sim/` | `make rtl_sim` |
| Synthesis | Design Compiler | `SYN/` | `make syn` |
| Equivalence | Formality | `formality/` | `make fm` |
| Pre-layout STA | PrimeTime | `STA/` | `make sta` |
| Gate-level sim | QuestaSim | `GLS/` | `make gls` |
| Place & Route + signoff | ICC2 + PrimeTime | `pnr/` | `cd pnr && make` |

Front-end steps run from `Auto_flow/` (`make all` runs all of them in order).

---

## 1. Design

The 11-bit payload is sent as two 15-bit words: a fixed header `15'h7EBE`, then `{DATA[10:0], P[3:0]}`. The receiver checks the syndrome and flags any 1-bit or 2-bit error.

<p align="center">
  <img src="docs/images/tx_fsm.png" width="48%">
  <img src="docs/images/rx_fsm.png" width="48%">
</p>

## 2. Verification

349 checks across TX, RX and full-loopback tests, plus 3 SVA properties. RTL outputs are compared against MATLAB automatically.

<p align="center">
  <img src="docs/images/verification_flow.png" width="32%">
  <img src="docs/images/matlab_vs_rtl.png" width="64%">
</p>

<p align="center"><img src="docs/images/top_waveform.png" width="850"></p>

```powershell
.\scripts\run_verify.ps1                         # simulate + compare with MATLAB
.\scripts\run_verify.ps1 -RunMatlab -WithCoverage  # full run with coverage
```

## 3. Synthesis and netlist checks

`compile_ultra -gate_clock` on SS/TT/FF libraries, 1.76 ns clock.

<p align="center"><img src="docs/images/schematic.png" width="420"></p>

| Formality: 44 points passed | GLS with SDF delays: 352/352 PASS |
|---|---|
| <img src="docs/images/formality.png"> | <img src="docs/images/gls_waveform.png"> |

## 4. Place & Route

Eight ICC2 stages, one folder each, all driven by one Makefile.

<p align="center"><img src="docs/images/pnr_flow.png" width="850"></p>

| Floorplan | Power plan | Placement |
|---|---|---|
| <img src="docs/images/floorplan.png"> | <img src="docs/images/powerplan.png"> | <img src="docs/images/placement.png"> |
| Core 17.3 × 16.8 µm, 12 rows, 58 pins | M9/M10 rings, M8–M10 mesh, M1 rails | 24 TAP cells, util 0.745 |

| Clock tree | Routed layout | Signal routing |
|---|---|---|
| <img src="docs/images/cts_tree.png"> | <img src="docs/images/routed.png"> | <img src="docs/images/routed_signals.png"> |
| 15 sinks, 4 levels, skew 0.17 ns | DRC 0, rows 100 % filled | Each colour is one metal layer |

## 5. Signoff

PrimeTime on SS / TT / FF with extracted SPEF: no setup or hold violations.

<p align="center">
  <img src="docs/images/drc_lvs.png" width="40%">
  <img src="docs/images/pnr_summary.png" width="56%">
</p>

---

## Repository structure

```
ASIC_Project/
├── matlab/       MATLAB golden model (ref_using_encode.m)
├── rtl/          TX.sv, RX.sv, Transceiver.sv
├── tb/           TB.sv + MATLAB vectors (tb/vectors/*.hex)
├── sim/          QuestaSim run / coverage / wave scripts and logs
├── scripts/      run_verify.ps1, verify_rtl.py (automated MATLAB check)
├── reports/      verification and coverage reports
├── SYN/          syn.tcl, cons.tcl, Reports/, Results/ (netlist, SDC, SDF)
├── formality/    fm_script.tcl + reports
├── STA/          sta.tcl + 5-corner reports
├── GLS/          run_gls.do + log
├── Auto_flow/    Makefile for the front-end flow
├── report/       Final project report (Word + PDF)
├── docs/images/  Images used in this README
└── pnr/          ICC2 flow: 1_ndm → 8_signoff, Makefile, summary/
    └── 7_routing/results/outputs/   GDS, DEF, SPEF, final netlist
```

## How to run P&R

```bash
cd pnr
make              # full flow: NDM → signoff
make cts GUI=1    # run up to one stage and keep the ICC2 GUI open
make reports      # collect key reports into pnr/summary/
make clean        # remove generated files, keep scripts
```

Each stage only re-runs when its script or an earlier stage changed.

## Tools

MATLAB · QuestaSim / ModelSim · Synopsys Design Compiler G-2012.06 · Formality · PrimeTime O-2018.06 · IC Compiler II O-2018.06 · Nangate 45 nm Open Cell Library · FreePDK45

## Team

| Name | GitHub |
|---|---|
| Hana Walaa Abdelhakim Abdallah | [@hanawalaa](https://github.com/hanawalaa) |
| Mohamed Abdelnasser Abouelkeir Ali | [@monasser10](https://github.com/monasser10) |
| Mohamed Eassam Ali Ibrahim | [@mohammedessam784](https://github.com/mohammedessam784) |
| Ahmed Mohamed Mohamed Abdulwahab | [@ahmed66mhmd](https://github.com/ahmed66mhmd) |
