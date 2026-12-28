onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider {TB Control}
add wave -noupdate /TB/clk
add wave -noupdate /TB/rst_n
add wave -noupdate /TB/test_phase
add wave -noupdate /TB/loopback_en
add wave -noupdate /TB/inject_error
add wave -noupdate -radix hexadecimal /TB/error_mask
add wave -noupdate -color Yellow -itemcolor Yellow -radix hexadecimal /TB/rx_direct_in
add wave -noupdate -divider {TX (TX0)}
add wave -noupdate /TB/Tx_start
add wave -noupdate -color {Medium Orchid} -radix hexadecimal /TB/Tx_data
add wave -noupdate /TB/DUT/TX0/current_state
add wave -noupdate -radix hexadecimal /TB/DUT/TX0/tx_data_reg
add wave -noupdate /TB/Tx_busy
add wave -noupdate -color Cyan -itemcolor Cyan -radix hexadecimal /TB/Tx_link_out
add wave -noupdate -divider {RX (RX0)}
add wave -noupdate -color Yellow -itemcolor Yellow -radix hexadecimal /TB/Rx_link_in
add wave -noupdate /TB/DUT/RX0/current_state
add wave -noupdate -radix hexadecimal /TB/DUT/RX0/Recieved_Data
add wave -noupdate -radix hexadecimal /TB/DUT/RX0/Recieved_parity
add wave -noupdate -radix hexadecimal /TB/DUT/RX0/Parity
add wave -noupdate -color {Medium Orchid} -radix binary /TB/DUT/RX0/S
add wave -noupdate /TB/DUT/RX0/word_err
add wave -noupdate -radix hexadecimal /TB/Rx_data
add wave -noupdate -color Yellow -itemcolor Yellow /TB/Rx_valid
add wave -noupdate /TB/Rx_error
add wave -noupdate -divider Assertions
add wave -noupdate /TB/a_no_valid_and_error
add wave -noupdate /TB/a_zero_data_when_invalid
add wave -noupdate /TB/a_no_outputs_unknown
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {54535 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1000
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ps} {182700 ps}
