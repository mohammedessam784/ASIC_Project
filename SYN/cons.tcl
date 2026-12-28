set CLK_NAME MASTER_CLK
set CLK_PER 1.76
set CLK_SETUP_SKEW 0.2
set CLK_HOLD_SKEW 0.1
set CLK_LAT 0
set CLK_RISE 0.05
set CLK_FALL 0.05


create_clock -name $CLK_NAME -period $CLK_PER -waveform "0  [expr $CLK_PER/2]" [get_ports clk]
set_clock_uncertainty -setup $CLK_SETUP_SKEW [get_clocks $CLK_NAME]
set_clock_uncertainty -hold $CLK_HOLD_SKEW  [get_clocks $CLK_NAME]
set_clock_transition -rise $CLK_RISE  [get_clocks $CLK_NAME]
set_clock_transition -fall $CLK_FALL  [get_clocks $CLK_NAME]
set_clock_latency $CLK_LAT [get_clocks $CLK_NAME]

set_dont_touch_network clk
set_false_path -from [get_ports rst_n]


set in_delay  [expr 0.2*$CLK_PER]
set out_delay [expr 0.2*$CLK_PER]

set_input_delay -max $in_delay -clock MASTER_CLK [get_ports Tx_start]
set_input_delay -max $in_delay -clock MASTER_CLK [get_ports Tx_data]
set_input_delay -max $in_delay -clock MASTER_CLK [get_ports Rx_link_in]


set_output_delay -max $out_delay -clock MASTER_CLK [get_ports Tx_busy]
set_output_delay -max $out_delay -clock MASTER_CLK [get_ports Tx_link_out]
set_output_delay -max $out_delay -clock MASTER_CLK [get_ports Rx_data]
set_output_delay -max $out_delay -clock MASTER_CLK [get_ports Rx_valid]
set_output_delay -max $out_delay -clock MASTER_CLK [get_ports Rx_error]

set_load 0.1 [get_port Tx_busy]
set_load 0.1 [get_port Tx_link_out]
set_load 0.1 [get_port Rx_data]
set_load 0.1 [get_port Rx_valid]
set_load 0.1 [get_port Rx_error]


set_leakage_optimization true
set_dynamic_optimization true


set_driving_cell -library NangateOpenCellLibrary_ss0p95v125c -lib_cell BUF_X2 -pin Z [get_port Tx_start]
set_driving_cell -library NangateOpenCellLibrary_ss0p95v125c -lib_cell BUF_X2 -pin Z [get_port Tx_data]
set_driving_cell -library NangateOpenCellLibrary_ss0p95v125c -lib_cell BUF_X2 -pin Z [get_port Rx_link_in]

set_operating_conditions \
    -min_library "NangateOpenCellLibrary_ff1p25vn40c" \
    -min         "low_temp" \
    -max_library "NangateOpenCellLibrary_ss0p95v125c" \
    -max         "slow"

set_wire_load_model -name 1K_hvratio_1_1 -library NangateOpenCellLibrary_ss0p95v125c
