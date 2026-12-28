module Transceiver (
    input  wire        clk,
    input  wire        rst_n,
    // TX Ports
    input  wire        Tx_start,
    input  wire [10:0] Tx_data,
    output wire        Tx_busy,
    output wire [14:0] Tx_link_out,
    // RX Ports
    input  wire [14:0] Rx_link_in,
    output wire [10:0] Rx_data,
    output wire        Rx_valid,
    output wire        Rx_error
);

    TX TX0 (
        .clk         (clk),
        .rst_n       (rst_n),
        .Tx_start    (Tx_start),
        .Tx_data     (Tx_data),
        .Tx_busy     (Tx_busy),
        .Tx_link_out (Tx_link_out)
    );

    RX RX0 (
        .clk         (clk),
        .rst_n       (rst_n),
        .Rx_link_in  (Rx_link_in),
        .Rx_data     (Rx_data),
        .Rx_valid    (Rx_valid),
        .Rx_error    (Rx_error)
    );

endmodule