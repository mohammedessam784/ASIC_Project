// IC Compiler II Verilog Writer
// Generated on 12/25/2026 at 00:48:05
// Library Name: Transceiver.dlib
// Block Name: Transceiver_routing
// User Label: 
// Write Command: write_verilog -include { all } ../results/outputs/Transceiver_pg.v
module Transceiver ( clk , rst_n , Tx_start , Tx_data , Tx_busy , 
    Tx_link_out , Rx_link_in , Rx_data , Rx_valid , Rx_error , VDD_1 , VSS_1 , 
    VDD , VSS ) ;
input  clk ;
input  rst_n ;
input  Tx_start ;
input  [10:0] Tx_data ;
output Tx_busy ;
output [14:0] Tx_link_out ;
input  [14:0] Rx_link_in ;
output [10:0] Rx_data ;
output Rx_valid ;
output Rx_error ;
inout  VDD_1 ;
inout  VSS_1 ;
input  VDD ;
input  VSS ;

wire \TX0/net115 ;
wire \TX0/next_state[0] ;
wire \TX0/tx_data_reg[1] ;
wire \TX0/tx_data_reg[2] ;
wire \TX0/tx_data_reg[5] ;
wire \TX0/tx_data_reg[7] ;
wire \TX0/current_state[1] ;
wire \RX0/current_state[0] ;
wire \RX0/current_state[1] ;
wire n1 ;
wire n2 ;
wire n9 ;
wire n12 ;
wire n13 ;
wire n76 ;
wire n78 ;
wire n79 ;
wire n80 ;
wire n81 ;
wire optlc_net_12 ;
wire n83 ;
wire n84 ;
wire n85 ;
wire n86 ;
wire n87 ;
wire n88 ;
wire optlc_net_13 ;
wire n90 ;
wire n91 ;
wire n92 ;
wire n93 ;
wire n94 ;
wire ctsbuf_net_17 ;
wire ctsbuf_net_28 ;
wire n97 ;
wire n98 ;
wire n99 ;
wire n100 ;
wire n101 ;
wire n102 ;
wire n103 ;
wire n104 ;
wire ctsbuf_net_39 ;
wire n106 ;
wire ctsbuf_net_410 ;
wire n108 ;
wire n109 ;
wire n110 ;
wire n111 ;
wire n112 ;
wire n113 ;
wire n114 ;
wire n115 ;
wire n116 ;
wire n117 ;
wire n118 ;
wire n119 ;
wire n120 ;
wire n121 ;
wire n122 ;
wire n123 ;
wire n124 ;
wire n125 ;
wire n126 ;
wire n127 ;
wire n128 ;
wire n129 ;
wire n130 ;
wire n131 ;
wire n132 ;
wire n133 ;
wire n134 ;
wire n135 ;
wire n136 ;
wire n137 ;
wire n138 ;
wire n139 ;
wire n140 ;
wire n141 ;
wire n142 ;
wire n143 ;
wire n144 ;
wire n145 ;
wire n146 ;
wire n147 ;
wire n148 ;
wire n149 ;
wire n150 ;
wire n151 ;
wire n152 ;
wire n153 ;
wire n155 ;
wire n156 ;
wire n157 ;
wire n158 ;
wire n159 ;
wire n160 ;
wire n161 ;
wire n162 ;
wire n163 ;
wire n164 ;
wire n165 ;
wire n166 ;
wire n167 ;
wire n168 ;
wire n169 ;
wire n170 ;
wire n171 ;
wire n172 ;
wire n173 ;
supply1 VDD ;
supply0 VSS ;
wire PLACE_HFSNET_0 ;
wire PLACE_HFSNET_1 ;
wire PLACE_HFSNET_2 ;
wire PLACE_HFSNET_3 ;
wire ctsbuf_net_511 ;
wire copt_net_14 ;
wire copt_net_15 ;
wire copt_net_16 ;
wire copt_net_17 ;
wire copt_net_18 ;
wire copt_net_19 ;
wire SYNOPSYS_UNCONNECTED_1 ;
wire SYNOPSYS_UNCONNECTED_2 ;
wire SYNOPSYS_UNCONNECTED_3 ;
wire SYNOPSYS_UNCONNECTED_4 ;
wire SYNOPSYS_UNCONNECTED_5 ;
wire SYNOPSYS_UNCONNECTED_6 ;
wire SYNOPSYS_UNCONNECTED_7 ;
wire SYNOPSYS_UNCONNECTED_8 ;
wire SYNOPSYS_UNCONNECTED_9 ;
wire SYNOPSYS_UNCONNECTED_10 ;

assign VDD_1 = VDD ;
assign VSS_1 = VSS ;

DFFR_X1 \TX0/current_state_reg[0] ( .D ( \TX0/next_state[0] ) , 
    .CK ( ctsbuf_net_410 ) , .RN ( PLACE_HFSNET_0 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_1 ) , .QN ( n2 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
DFFS_X1 \TX0/current_state_reg[1] ( .D ( copt_net_14 ) , 
    .CK ( ctsbuf_net_410 ) , .SN ( rst_n ) , .Q ( SYNOPSYS_UNCONNECTED_2 ) , 
    .QN ( \TX0/current_state[1] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[0] ( .D ( Tx_data[0] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_1 ) , .Q ( SYNOPSYS_UNCONNECTED_3 ) , .QN ( n108 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[1] ( .D ( Tx_data[1] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_1 ) , .Q ( \TX0/tx_data_reg[1] ) , .QN ( n103 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[2] ( .D ( Tx_data[2] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_0 ) , .Q ( \TX0/tx_data_reg[2] ) , .QN ( n101 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[3] ( .D ( Tx_data[3] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_1 ) , .Q ( SYNOPSYS_UNCONNECTED_4 ) , .QN ( n97 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[4] ( .D ( Tx_data[4] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_0 ) , .Q ( SYNOPSYS_UNCONNECTED_5 ) , .QN ( n99 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[5] ( .D ( Tx_data[5] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( rst_n ) , .Q ( \TX0/tx_data_reg[5] ) , .QN ( n104 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[6] ( .D ( Tx_data[6] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( rst_n ) , .Q ( SYNOPSYS_UNCONNECTED_6 ) , .QN ( n9 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[7] ( .D ( Tx_data[7] ) , .CK ( ctsbuf_net_28 ) , 
    .RN ( rst_n ) , .Q ( \TX0/tx_data_reg[7] ) , .QN ( n100 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[8] ( .D ( Tx_data[8] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( rst_n ) , .Q ( SYNOPSYS_UNCONNECTED_7 ) , .QN ( n98 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[9] ( .D ( Tx_data[9] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_0 ) , .Q ( SYNOPSYS_UNCONNECTED_8 ) , .QN ( n12 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[10] ( .D ( Tx_data[10] ) , 
    .CK ( ctsbuf_net_17 ) , .RN ( rst_n ) , .Q ( SYNOPSYS_UNCONNECTED_9 ) , 
    .QN ( n13 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
DFFS_X1 \RX0/current_state_reg[0] ( .D ( n87 ) , .CK ( ctsbuf_net_410 ) , 
    .SN ( PLACE_HFSNET_1 ) , .Q ( n102 ) , .QN ( \RX0/current_state[0] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
SDFFS_X1 \RX0/current_state_reg[1] ( .D ( optlc_net_13 ) , 
    .SI ( copt_net_16 ) , .SE ( Rx_error ) , .CK ( ctsbuf_net_410 ) , 
    .SN ( PLACE_HFSNET_1 ) , .Q ( SYNOPSYS_UNCONNECTED_10 ) , 
    .QN ( \RX0/current_state[1] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
NAND2_X1 U95 ( .A1 ( copt_net_17 ) , .A2 ( \TX0/current_state[1] ) , 
    .ZN ( n173 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U96 ( .A ( n133 ) , .B ( n132 ) , .ZN ( n76 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X1 U97 ( .A ( Rx_link_in[4] ) , .ZN ( n91 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
AND2_X1 U98 ( .A1 ( n138 ) , .A2 ( n137 ) , .ZN ( n79 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
OR2_X1 U99 ( .A1 ( copt_net_17 ) , .A2 ( copt_net_19 ) , .ZN ( n1 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
LOGIC0_X1 OPT_optlc_484 ( .Z ( optlc_net_12 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U102 ( .A ( n78 ) , .B ( Rx_link_in[4] ) , .ZN ( n109 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U103 ( .A ( Rx_link_in[11] ) , .ZN ( n78 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
NAND2_X1 U104 ( .A1 ( n87 ) , .A2 ( n90 ) , .ZN ( Rx_valid ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
NAND2_X1 U105 ( .A1 ( n139 ) , .A2 ( copt_net_15 ) , .ZN ( n87 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U106 ( .A ( n150 ) , .ZN ( n80 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U107 ( .A ( n148 ) , .ZN ( n81 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U108 ( .A ( n144 ) , .ZN ( n83 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U109 ( .A ( n149 ) , .ZN ( n84 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U110 ( .A ( n152 ) , .ZN ( n85 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U111 ( .A ( n151 ) , .ZN ( n86 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U112 ( .A ( Rx_link_in[11] ) , .ZN ( n150 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U113 ( .A ( Rx_link_in[14] ) , .B ( Rx_link_in[11] ) , .ZN ( n125 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U114 ( .A ( n145 ) , .ZN ( n88 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
LOGIC1_X1 OPT_optlc_485 ( .Z ( optlc_net_13 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U116 ( .A ( n93 ) , .ZN ( n90 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U117 ( .A ( n93 ) , .ZN ( n94 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U118 ( .A ( n127 ) , .B ( n126 ) , .ZN ( n140 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U119 ( .A ( n129 ) , .B ( n128 ) , .ZN ( n133 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
BUF_X1 OPT_copt_h_inst_494 ( .A ( n1 ) , .Z ( copt_net_14 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
NAND4_X1 U121 ( .A1 ( n143 ) , .A2 ( n140 ) , .A3 ( n141 ) , .A4 ( n142 ) , 
    .ZN ( n92 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U122 ( .A ( n131 ) , .B ( n130 ) , .ZN ( n132 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U123 ( .A ( n133 ) , .B ( n132 ) , .ZN ( n142 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
NOR2_X1 U124 ( .A1 ( n94 ) , .A2 ( n149 ) , .ZN ( Rx_data[6] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
AND4_X1 U125 ( .A1 ( n76 ) , .A2 ( n143 ) , .A3 ( n140 ) , .A4 ( n141 ) , 
    .ZN ( n93 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
AND3_X1 U126 ( .A1 ( n140 ) , .A2 ( n76 ) , .A3 ( n143 ) , .ZN ( n139 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U127 ( .A ( Rx_link_in[7] ) , .B ( Rx_link_in[9] ) , .ZN ( n123 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U128 ( .A ( Rx_link_in[6] ) , .B ( Rx_link_in[5] ) , .ZN ( n129 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U129 ( .A ( Rx_link_in[8] ) , .B ( Rx_link_in[10] ) , .ZN ( n128 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X8 CTS_cts_inv_96413 ( .A ( ctsbuf_net_39 ) , .ZN ( ctsbuf_net_17 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NAND2_X1 U131 ( .A1 ( n121 ) , .A2 ( n120 ) , .ZN ( n143 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X2 CTS_cts_inv_97414 ( .A ( ctsbuf_net_39 ) , .ZN ( ctsbuf_net_28 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X8 CTS_cts_inv_102419 ( .A ( \TX0/net115 ) , .ZN ( ctsbuf_net_39 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U134 ( .A1 ( \RX0/current_state[1] ) , .A2 ( n102 ) , .ZN ( n141 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U135 ( .A1 ( \RX0/current_state[1] ) , .A2 ( n139 ) , 
    .ZN ( Rx_error ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X2 U136 ( .A ( \TX0/tx_data_reg[7] ) , .B ( n108 ) , .ZN ( n169 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U137 ( .A1 ( n136 ) , .A2 ( n135 ) , .ZN ( n137 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X1 U138 ( .A ( Rx_link_in[12] ) , .ZN ( n151 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X1 U139 ( .A ( Rx_link_in[13] ) , .ZN ( n152 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X1 U140 ( .A ( Rx_link_in[14] ) , .ZN ( n153 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X1 U141 ( .A ( Rx_link_in[5] ) , .ZN ( n144 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X1 U142 ( .A ( Rx_link_in[9] ) , .ZN ( n148 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U143 ( .A ( n125 ) , .B ( n124 ) , .ZN ( n126 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U144 ( .A ( Rx_link_in[13] ) , .B ( Rx_link_in[2] ) , .ZN ( n124 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U145 ( .A ( n122 ) , .B ( n123 ) , .ZN ( n127 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U146 ( .A ( Rx_link_in[13] ) , .B ( Rx_link_in[1] ) , .ZN ( n130 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U147 ( .A ( Rx_link_in[7] ) , .B ( Rx_link_in[12] ) , .ZN ( n131 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U148 ( .A ( n123 ) , .B ( n113 ) , .ZN ( n116 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U149 ( .A ( n112 ) , .B ( Rx_link_in[12] ) , .ZN ( n113 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U150 ( .A ( Rx_link_in[0] ) , .ZN ( n112 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U151 ( .A ( n110 ) , .B ( Rx_link_in[14] ) , .ZN ( n111 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U152 ( .A ( Rx_link_in[3] ) , .ZN ( n110 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U153 ( .A ( n109 ) , .B ( n129 ) , .ZN ( n114 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X1 U154 ( .A ( Rx_link_in[10] ) , .ZN ( n149 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U155 ( .A ( n128 ) , .B ( n111 ) , .ZN ( n115 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X1 U156 ( .A ( Rx_link_in[6] ) , .ZN ( n145 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X1 U157 ( .A ( n114 ) , .ZN ( n119 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U158 ( .A ( n147 ) , .ZN ( n106 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U159 ( .A ( Rx_link_in[7] ) , .ZN ( n146 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X1 U160 ( .A ( n116 ) , .ZN ( n117 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U161 ( .A ( Rx_link_in[8] ) , .ZN ( n147 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
NOR4_X1 U162 ( .A1 ( n134 ) , .A2 ( \RX0/current_state[1] ) , .A3 ( n88 ) , 
    .A4 ( n106 ) , .ZN ( n138 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U163 ( .A ( Rx_link_in[8] ) , .B ( Rx_link_in[6] ) , .ZN ( n122 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X1 U164 ( .A ( n115 ) , .ZN ( n118 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U165 ( .A1 ( n90 ) , .A2 ( n153 ) , .ZN ( Rx_data[10] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U166 ( .A1 ( n94 ) , .A2 ( n152 ) , .ZN ( Rx_data[9] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U167 ( .A1 ( n90 ) , .A2 ( n151 ) , .ZN ( Rx_data[8] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U168 ( .A1 ( n94 ) , .A2 ( n150 ) , .ZN ( Rx_data[7] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U169 ( .A1 ( n92 ) , .A2 ( n148 ) , .ZN ( Rx_data[5] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U170 ( .A1 ( n92 ) , .A2 ( n147 ) , .ZN ( Rx_data[4] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U171 ( .A1 ( n92 ) , .A2 ( n146 ) , .ZN ( Rx_data[3] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U172 ( .A1 ( n92 ) , .A2 ( n145 ) , .ZN ( Rx_data[2] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U173 ( .A1 ( n92 ) , .A2 ( n144 ) , .ZN ( Rx_data[1] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U174 ( .A1 ( n92 ) , .A2 ( n91 ) , .ZN ( Rx_data[0] ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
NAND3_X1 U175 ( .A1 ( n114 ) , .A2 ( n115 ) , .A3 ( n116 ) , .ZN ( n121 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NAND3_X1 U176 ( .A1 ( n119 ) , .A2 ( n118 ) , .A3 ( n117 ) , .ZN ( n120 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
NAND2_X1 U177 ( .A1 ( n81 ) , .A2 ( n102 ) , .ZN ( n134 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
NAND4_X1 U178 ( .A1 ( n86 ) , .A2 ( n80 ) , .A3 ( Rx_link_in[7] ) , 
    .A4 ( Rx_link_in[14] ) , .ZN ( n136 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
NAND4_X1 U179 ( .A1 ( n84 ) , .A2 ( n83 ) , .A3 ( n85 ) , 
    .A4 ( Rx_link_in[4] ) , .ZN ( n135 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
AND2_X1 U180 ( .A1 ( copt_net_17 ) , .A2 ( Tx_start ) , 
    .ZN ( \TX0/next_state[0] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
NAND2_X1 U181 ( .A1 ( PLACE_HFSNET_3 ) , .A2 ( PLACE_HFSNET_2 ) , 
    .ZN ( Tx_busy ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
XOR2_X2 U182 ( .A ( n101 ) , .B ( \TX0/tx_data_reg[1] ) , .Z ( n158 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
XOR2_X2 U183 ( .A ( n98 ) , .B ( n169 ) , .Z ( n155 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XOR2_X1 U184 ( .A ( n97 ) , .B ( \TX0/tx_data_reg[5] ) , .Z ( n166 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X2 U185 ( .A ( n155 ) , .B ( n166 ) , .ZN ( n157 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
NOR2_X1 U186 ( .A1 ( n157 ) , .A2 ( n158 ) , .ZN ( n156 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
AOI211_X1 U187 ( .C1 ( n158 ) , .C2 ( n157 ) , .A ( n173 ) , .B ( n156 ) , 
    .ZN ( Tx_link_out[0] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
OAI21_X1 U188 ( .B1 ( n9 ) , .B2 ( n173 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[10] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
OAI21_X1 U189 ( .B1 ( n173 ) , .B2 ( n100 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[11] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
OAI21_X1 U190 ( .B1 ( n173 ) , .B2 ( n98 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[12] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
OAI21_X1 U191 ( .B1 ( n12 ) , .B2 ( n173 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[13] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
OAI21_X1 U192 ( .B1 ( n13 ) , .B2 ( n173 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[14] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
XOR2_X1 U193 ( .A ( n12 ) , .B ( n98 ) , .Z ( n160 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XOR2_X1 U194 ( .A ( n99 ) , .B ( n9 ) , .Z ( n159 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U195 ( .A ( n158 ) , .B ( n159 ) , .ZN ( n170 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X2 U196 ( .A ( n170 ) , .B ( n160 ) , .ZN ( n161 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X2 U197 ( .A ( n161 ) , .B ( n97 ) , .ZN ( n162 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
OAI21_X1 U198 ( .B1 ( n162 ) , .B2 ( PLACE_HFSNET_2 ) , 
    .A ( PLACE_HFSNET_3 ) , .ZN ( Tx_link_out[1] ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U199 ( .A ( n13 ) , .B ( n100 ) , .ZN ( n164 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XOR2_X1 U200 ( .A ( n99 ) , .B ( \TX0/tx_data_reg[2] ) , .Z ( n163 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U201 ( .A ( n164 ) , .B ( n163 ) , .ZN ( n165 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U202 ( .A ( n12 ) , .B ( n165 ) , .ZN ( n167 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U203 ( .A ( n167 ) , .B ( n166 ) , .ZN ( n168 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
OAI21_X1 U204 ( .B1 ( n173 ) , .B2 ( n168 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[2] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
XNOR2_X1 U205 ( .A ( n13 ) , .B ( n169 ) , .ZN ( n171 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
XNOR2_X1 U206 ( .A ( n171 ) , .B ( n170 ) , .ZN ( n172 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
OAI21_X1 U207 ( .B1 ( PLACE_HFSNET_2 ) , .B2 ( n172 ) , 
    .A ( PLACE_HFSNET_3 ) , .ZN ( Tx_link_out[3] ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
OAI21_X1 U208 ( .B1 ( PLACE_HFSNET_2 ) , .B2 ( n108 ) , 
    .A ( PLACE_HFSNET_3 ) , .ZN ( Tx_link_out[4] ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
OAI21_X1 U209 ( .B1 ( PLACE_HFSNET_2 ) , .B2 ( n103 ) , 
    .A ( PLACE_HFSNET_3 ) , .ZN ( Tx_link_out[5] ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
NOR2_X1 U210 ( .A1 ( PLACE_HFSNET_2 ) , .A2 ( n101 ) , 
    .ZN ( Tx_link_out[6] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
OAI21_X1 U211 ( .B1 ( PLACE_HFSNET_2 ) , .B2 ( n97 ) , .A ( PLACE_HFSNET_3 ) , 
    .ZN ( Tx_link_out[7] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
NOR2_X1 U212 ( .A1 ( PLACE_HFSNET_2 ) , .A2 ( n99 ) , .ZN ( Tx_link_out[8] ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
OAI21_X1 U213 ( .B1 ( n173 ) , .B2 ( n104 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[9] ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
CLKGATETST_X1 \TX0/clk_gate_tx_data_reg_reg/latch ( .CK ( clk ) , 
    .E ( \TX0/next_state[0] ) , .SE ( optlc_net_12 ) , .GCK ( \TX0/net115 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
BUF_X1 PLACE_HFSBUF_74_0 ( .A ( rst_n ) , .Z ( PLACE_HFSNET_0 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!0 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!1 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!2 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!3 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!4 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!5 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!6 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!7 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!8 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!9 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!10 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!11 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!12 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!13 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!14 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!15 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!16 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!17 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!18 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!19 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!20 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!21 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!22 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
TAP \tapfiller!TAP!TAP!23 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
BUF_X1 PLACE_HFSBUF_26_1 ( .A ( rst_n ) , .Z ( PLACE_HFSNET_1 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
BUF_X1 PLACE_HFSBUF_111_2 ( .A ( n173 ) , .Z ( PLACE_HFSNET_2 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
BUF_X1 PLACE_HFSBUF_32_3 ( .A ( n1 ) , .Z ( PLACE_HFSNET_3 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
INV_X2 CTS_cts_inv_112429 ( .A ( ctsbuf_net_511 ) , .ZN ( ctsbuf_net_410 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
INV_X2 CTS_cts_inv_117434 ( .A ( clk ) , .ZN ( ctsbuf_net_511 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
BUF_X16 OPT_copt_h_inst_495 ( .A ( n79 ) , .Z ( copt_net_15 ) , .VDD ( VDD ) , 
    .VSS ( VSS ) ) ;
BUF_X8 OPT_copt_h_inst_496 ( .A ( \RX0/current_state[0] ) , 
    .Z ( copt_net_16 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
BUF_X16 OPT_copt_h_inst_497 ( .A ( copt_net_18 ) , .Z ( copt_net_17 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
CLKBUF_X1 OPT_copt_h_inst_498 ( .A ( n2 ) , .Z ( copt_net_18 ) , 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
BUF_X1 OPT_copt_h_inst_499 ( .A ( \TX0/current_state[1] ) , 
    .Z ( copt_net_19 ) , .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X8 \xofiller!FILLER_FILLCELL_X8_!FILLCELL_X8!x103200y64000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X4 \xofiller!FILLER_FILLCELL_X4_!FILLCELL_X4!x118400y148000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X4 \xofiller!FILLER_FILLCELL_X4_!FILLCELL_X4!x78500y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X4 \xofiller!FILLER_FILLCELL_X4_!FILLCELL_X4!x89900y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X4 \xofiller!FILLER_FILLCELL_X4_!FILLCELL_X4!x103200y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X4 \xofiller!FILLER_FILLCELL_X4_!FILLCELL_X4!x137400y204000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X4 \xofiller!FILLER_FILLCELL_X4_!FILLCELL_X4!x156400y204000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x88000y64000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x97500y64000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x95600y64000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x120300y64000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x118400y64000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x203900y64000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x202000y64000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x211500y64000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x221000y64000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x50000y92000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x143100y92000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x141200y92000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x203900y92000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x202000y92000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x211500y92000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x221000y92000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x221000y120000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x59500y148000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x70900y148000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x84200y148000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x97500y148000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x126000y148000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x177300y148000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x213400y148000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x50000y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x61400y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x72800y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x97500y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x114600y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x112700y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x110800y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x131700y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x129800y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x127900y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x160200y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x158300y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x221000y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x219100y176000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x55700y204000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x53800y204000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x69000y204000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x97500y204000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x188700y204000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x186800y204000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x211500y204000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X2 \xofiller!FILLER_FILLCELL_X2_!FILLCELL_X2!x221000y204000 ( 
    .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_0 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_1 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_2 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_3 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_4 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_5 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_6 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_7 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_8 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_9 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_10 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_11 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_12 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_13 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_14 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_15 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_16 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_17 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_18 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_19 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_20 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_21 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_22 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_23 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_24 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_25 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_26 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_27 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_28 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_29 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_30 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_31 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_32 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_33 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_34 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_35 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_36 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_37 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_38 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_39 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_40 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_41 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_42 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_43 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_44 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_45 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_46 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_47 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_48 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_49 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_50 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_51 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_52 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
FILLCELL_X1 MFILL_53 ( .VDD ( VDD ) , .VSS ( VSS ) ) ;
endmodule


