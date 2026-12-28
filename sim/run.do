# sim/run.do — Compile & simulate Transceiver TB shell in QuestaSim
# Run from ASIC/sim/ directory

# --- Paths (adjust TB_FILE to match your actual filename in tb/) ---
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

# --- Compile RTL & TB (SystemVerilog) ---
vlog -sv +acc \
    $RTL_DIR/TX.sv \
    $RTL_DIR/RX.sv \
    $RTL_DIR/Transceiver.sv \
    $TB_FILE

# --- Load simulation (assertdebug enables SVA status in Wave/Assertions tab) ---
vsim -voptargs=+acc -assertdebug -l sim.log work.$TOP

# --- Add organized waveforms when running in GUI mode ---
if {![batch_mode]} {
    do wave.do
}


run -all

if {![batch_mode]} {
    wave zoom full
}