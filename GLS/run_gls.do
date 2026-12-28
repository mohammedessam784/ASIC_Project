# --- Paths ---
set STD_CELL_V "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Verilog/NangateOpenCellLibrary.v"
set NETLIST_V  "../SYN/Results/Transceiver_netlist.v"
set SDF_FILE   "../SYN/Results/Transceiver_netlist.sdf"
set TB_FILE    "../tb/TB.sv"

set TOP        "TB"
set DUT_INST   "/TB/DUT"

# --- Clean & recreate work library ---
quit -sim
if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work

# --- Compile Standard Cell Library, Netlist, and Testbench ---
vlog -timescale 1ns/1ps $STD_CELL_V
vlog -timescale 1ns/1ps $NETLIST_V
vlog -sv $TB_FILE

# --- Load Simulation with SDF Backannotation ---
# Use -sdfmax for worst-case (setup), or change to -sdfmin for best-case (hold)
vsim -voptargs="+acc" -assertdebug -t 1ps \
     -sdfmax ${DUT_INST}=${SDF_FILE} \
     -l gls.log \
     work.$TOP

# --- Add top-level waves (GUI mode only) ---
if {![batch_mode]} {
    add wave -noupdate -divider {TB Control}
    add wave -noupdate /TB/clk
    add wave -noupdate /TB/rst_n
    add wave -noupdate /TB/test_phase
    add wave -noupdate /TB/loopback_en
    add wave -noupdate /TB/inject_error
    add wave -noupdate -radix hexadecimal /TB/error_mask
    add wave -noupdate -color Yellow -itemcolor Yellow -radix hexadecimal /TB/rx_direct_in

    add wave -noupdate -divider {TX Ports}
    add wave -noupdate /TB/Tx_start
    add wave -noupdate -color {Medium Orchid} -radix hexadecimal /TB/Tx_data
    add wave -noupdate /TB/Tx_busy
    add wave -noupdate -color Cyan -itemcolor Cyan -radix hexadecimal /TB/Tx_link_out

    add wave -noupdate -divider {RX Ports}
    add wave -noupdate -color Yellow -itemcolor Yellow -radix hexadecimal /TB/Rx_link_in
    add wave -noupdate -radix hexadecimal /TB/Rx_data
    add wave -noupdate -color Yellow -itemcolor Yellow /TB/Rx_valid
    add wave -noupdate /TB/Rx_error

    add wave -noupdate -divider {Assertions}
    add wave -noupdate /TB/a_no_valid_and_error
    add wave -noupdate /TB/a_zero_data_when_invalid
    add wave -noupdate /TB/a_no_outputs_unknown

    configure wave -namecolwidth 150
    configure wave -valuecolwidth 100
    configure wave -signalnamewidth 1
    configure wave -timelineunits ns
}

run -all

if {![batch_mode]} {
    wave zoom full
}
