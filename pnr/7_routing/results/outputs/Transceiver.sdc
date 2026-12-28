################################################################################
#
# Design name:  Transceiver_routing
#
# Created by icc2 write_sdc on Fri Dec 25 00:48:05 2026
#
################################################################################

set sdc_version 2.1
set_units -time ns -resistance MOhm -capacitance fF -voltage V -current mA

################################################################################
#
# Units
# time_unit               : 1e-09
# resistance_unit         : 1000000
# capacitive_load_unit    : 1e-15
# voltage_unit            : 1
# current_unit            : 0.001
# power_unit              : 1e-09
################################################################################


# Mode: default
# Corner: default
# Scenario: default

# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 67; \
#   /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 68; \
#   /mnt/hgfs/ASIC_Shared/project/ASIC_project/pnr/6_cts/script/cts.tcl, line \
#   38; /mnt/hgfs/ASIC_Shared/project/ASIC_project/pnr/6_cts/script/cts.tcl, line 87
create_clock -name MASTER_CLK -period 1.76 -waveform {0 0.88} [get_ports {clk}]
set_propagated_clock [get_ports {clk}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 75
set_false_path -from [get_ports {rst_n}]
set_load -pin_load 0.1 [get_ports {Tx_busy}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[14]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[13]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[12]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[11]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[10]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[9]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[8]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[7]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[6]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[5]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[4]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[3]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[2]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[1]}]
set_load -pin_load 0.1 [get_ports {Tx_link_out[0]}]
set_load -pin_load 0.1 [get_ports {Rx_data[10]}]
set_load -pin_load 0.1 [get_ports {Rx_data[9]}]
set_load -pin_load 0.1 [get_ports {Rx_data[8]}]
set_load -pin_load 0.1 [get_ports {Rx_data[7]}]
set_load -pin_load 0.1 [get_ports {Rx_data[6]}]
set_load -pin_load 0.1 [get_ports {Rx_data[5]}]
set_load -pin_load 0.1 [get_ports {Rx_data[4]}]
set_load -pin_load 0.1 [get_ports {Rx_data[3]}]
set_load -pin_load 0.1 [get_ports {Rx_data[2]}]
set_load -pin_load 0.1 [get_ports {Rx_data[1]}]
set_load -pin_load 0.1 [get_ports {Rx_data[0]}]
set_load -pin_load 0.1 [get_ports {Rx_valid}]
set_load -pin_load 0.1 [get_ports {Rx_error}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 9
set_operating_conditions -analysis_type on_chip_variation -max slow -min \
    low_temp -max_library NangateOpenCellLibrary_ss0p95v125c -min_library \
    NangateOpenCellLibrary_ff1p25vn40c
# -origin user
set_clock_latency 0 [get_clocks {MASTER_CLK}]
# Set latency for io paths.
set_clock_uncertainty 0.05 [get_clocks {MASTER_CLK}]
set_clock_transition 0.18 [get_clocks {MASTER_CLK}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 11
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_start}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 12
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_data[10]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 13
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_data[9]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 14
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_data[8]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 15
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_data[7]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 16
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_data[6]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 17
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_data[5]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 18
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_data[4]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 19
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_data[3]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 20
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_data[2]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 21
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_data[1]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 22
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Tx_data[0]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 23
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[14]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 24
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[13]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 25
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[12]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 26
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[11]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 27
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[10]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 28
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[9]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 29
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[8]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 30
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[7]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 31
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[6]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 32
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[5]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 33
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[4]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 34
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[3]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 35
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[2]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 36
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[1]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 37
set_driving_cell -lib_cell BUF_X2 -pin Z -library \
    NangateOpenCellLibrary_ss0p95v125c [get_ports {Rx_link_in[0]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 76
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_start}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 77
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_data[10]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 78
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_data[9]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 79
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_data[8]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 80
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_data[7]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 81
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_data[6]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 82
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_data[5]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 83
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_data[4]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 84
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_data[3]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 85
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_data[2]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 86
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_data[1]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 87
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_data[0]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 103
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_busy}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 104
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[14]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 105
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[13]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 106
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[12]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 107
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[11]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 108
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[10]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 109
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[9]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 110
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[8]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 111
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[7]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 112
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[6]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 113
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[5]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 114
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[4]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 115
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[3]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 116
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[2]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 117
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[1]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 118
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Tx_link_out[0]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 88
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[14]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 89
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[13]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 90
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[12]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 91
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[11]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 92
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[10]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 93
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[9]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 94
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[8]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 95
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[7]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 96
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[6]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 97
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[5]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 98
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[4]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 99
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[3]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 100
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[2]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 101
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[1]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 102
set_input_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_link_in[0]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 119
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_data[10]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 120
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_data[9]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 121
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_data[8]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 122
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_data[7]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 123
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_data[6]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 124
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_data[5]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 125
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_data[4]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 126
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_data[3]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 127
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_data[2]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 128
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_data[1]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 129
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_data[0]}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 130
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_valid}]
# /mnt/hgfs/ASIC_Shared/project/ASIC_project/SYN/Results/Transceiver_netlist.sdc, \
#   line 131
set_output_delay -clock [get_clocks {MASTER_CLK}] -max 0.352 [get_ports \
    {Rx_error}]
set_max_transition 0.15 [get_clocks {MASTER_CLK}] -clock_path
