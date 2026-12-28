# sim/run_cov.do — Compile, simulate, save UCDB, and print DUT coverage
# Run from ASIC/sim/ directory

set RTL_DIR "../rtl"
set TB_FILE "../tb/TB.sv"
set TOP     "TB"

# --- Clean & recreate work library ---
quit -sim
if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

# --- Compile ONLY RTL with coverage: s(statement) b(branch) c(cond) e(expr) t(toggle) f(fsm) ---
vlog -sv +cover=sbcetf +acc \
    $RTL_DIR/TX.sv \
    $RTL_DIR/RX.sv \
    $RTL_DIR/Transceiver.sv

# --- Compile TB without +cover (SVAs are still tracked by -coverage) ---
vlog -sv +acc $TB_FILE

# --- Load simulation with coverage + assertion debug enabled ---
vsim -voptargs=+acc -coverage -assertdebug -l sim.log work.$TOP

# --- Keep vsim open at $finish so UCDB saves and reports run cleanly in GUI & batch ---
onfinish stop
coverage save -onexit cov.ucdb

run -all

# --- Save snapshot immediately & print coverage reports ---
coverage save cov.ucdb
echo "=================================================================="
echo "                  COVERAGE SUMMARY (cov.ucdb)"
echo "=================================================================="
vcover report -summary cov.ucdb

# Dump full per-module / per-line / FSM / toggle / assertion breakdown to a file
vcover report -details -code bcesft -assert -output cov_report.txt cov.ucdb
echo "Full detailed report written to: [pwd]/cov_report.txt"