// IC Compiler II Verilog Writer
// Generated on 12/25/2026 at 00:48:05
// Library Name: Transceiver.dlib
// Block Name: Transceiver_routing
// User Label: 
// Write Command: write_verilog -exclude { pg_objects physical_only_cells } ../results/outputs/Transceiver.v
module Transceiver ( clk , rst_n , Tx_start , Tx_data , Tx_busy , 
    Tx_link_out , Rx_link_in , Rx_data , Rx_valid , Rx_error ) ;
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

DFFR_X1 \TX0/current_state_reg[0] ( .D ( \TX0/next_state[0] ) , 
    .CK ( ctsbuf_net_410 ) , .RN ( PLACE_HFSNET_0 ) , 
    .Q ( SYNOPSYS_UNCONNECTED_1 ) , .QN ( n2 ) ) ;
DFFS_X1 \TX0/current_state_reg[1] ( .D ( copt_net_14 ) , 
    .CK ( ctsbuf_net_410 ) , .SN ( rst_n ) , .Q ( SYNOPSYS_UNCONNECTED_2 ) , 
    .QN ( \TX0/current_state[1] ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[0] ( .D ( Tx_data[0] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_1 ) , .Q ( SYNOPSYS_UNCONNECTED_3 ) , .QN ( n108 ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[1] ( .D ( Tx_data[1] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_1 ) , .Q ( \TX0/tx_data_reg[1] ) , .QN ( n103 ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[2] ( .D ( Tx_data[2] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_0 ) , .Q ( \TX0/tx_data_reg[2] ) , .QN ( n101 ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[3] ( .D ( Tx_data[3] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_1 ) , .Q ( SYNOPSYS_UNCONNECTED_4 ) , .QN ( n97 ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[4] ( .D ( Tx_data[4] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_0 ) , .Q ( SYNOPSYS_UNCONNECTED_5 ) , .QN ( n99 ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[5] ( .D ( Tx_data[5] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( rst_n ) , .Q ( \TX0/tx_data_reg[5] ) , .QN ( n104 ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[6] ( .D ( Tx_data[6] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( rst_n ) , .Q ( SYNOPSYS_UNCONNECTED_6 ) , .QN ( n9 ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[7] ( .D ( Tx_data[7] ) , .CK ( ctsbuf_net_28 ) , 
    .RN ( rst_n ) , .Q ( \TX0/tx_data_reg[7] ) , .QN ( n100 ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[8] ( .D ( Tx_data[8] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( rst_n ) , .Q ( SYNOPSYS_UNCONNECTED_7 ) , .QN ( n98 ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[9] ( .D ( Tx_data[9] ) , .CK ( ctsbuf_net_17 ) , 
    .RN ( PLACE_HFSNET_0 ) , .Q ( SYNOPSYS_UNCONNECTED_8 ) , .QN ( n12 ) ) ;
DFFR_X1 \TX0/tx_data_reg_reg[10] ( .D ( Tx_data[10] ) , 
    .CK ( ctsbuf_net_17 ) , .RN ( rst_n ) , .Q ( SYNOPSYS_UNCONNECTED_9 ) , 
    .QN ( n13 ) ) ;
DFFS_X1 \RX0/current_state_reg[0] ( .D ( n87 ) , .CK ( ctsbuf_net_410 ) , 
    .SN ( PLACE_HFSNET_1 ) , .Q ( n102 ) , .QN ( \RX0/current_state[0] ) ) ;
SDFFS_X1 \RX0/current_state_reg[1] ( .D ( optlc_net_13 ) , 
    .SI ( copt_net_16 ) , .SE ( Rx_error ) , .CK ( ctsbuf_net_410 ) , 
    .SN ( PLACE_HFSNET_1 ) , .Q ( SYNOPSYS_UNCONNECTED_10 ) , 
    .QN ( \RX0/current_state[1] ) ) ;
NAND2_X1 U95 ( .A1 ( copt_net_17 ) , .A2 ( \TX0/current_state[1] ) , 
    .ZN ( n173 ) ) ;
XNOR2_X1 U96 ( .A ( n133 ) , .B ( n132 ) , .ZN ( n76 ) ) ;
INV_X1 U97 ( .A ( Rx_link_in[4] ) , .ZN ( n91 ) ) ;
AND2_X1 U98 ( .A1 ( n138 ) , .A2 ( n137 ) , .ZN ( n79 ) ) ;
OR2_X1 U99 ( .A1 ( copt_net_17 ) , .A2 ( copt_net_19 ) , .ZN ( n1 ) ) ;
LOGIC0_X1 OPT_optlc_484 ( .Z ( optlc_net_12 ) ) ;
XNOR2_X1 U102 ( .A ( n78 ) , .B ( Rx_link_in[4] ) , .ZN ( n109 ) ) ;
INV_X1 U103 ( .A ( Rx_link_in[11] ) , .ZN ( n78 ) ) ;
NAND2_X1 U104 ( .A1 ( n87 ) , .A2 ( n90 ) , .ZN ( Rx_valid ) ) ;
NAND2_X1 U105 ( .A1 ( n139 ) , .A2 ( copt_net_15 ) , .ZN ( n87 ) ) ;
INV_X1 U106 ( .A ( n150 ) , .ZN ( n80 ) ) ;
INV_X1 U107 ( .A ( n148 ) , .ZN ( n81 ) ) ;
INV_X1 U108 ( .A ( n144 ) , .ZN ( n83 ) ) ;
INV_X1 U109 ( .A ( n149 ) , .ZN ( n84 ) ) ;
INV_X1 U110 ( .A ( n152 ) , .ZN ( n85 ) ) ;
INV_X1 U111 ( .A ( n151 ) , .ZN ( n86 ) ) ;
INV_X1 U112 ( .A ( Rx_link_in[11] ) , .ZN ( n150 ) ) ;
XNOR2_X1 U113 ( .A ( Rx_link_in[14] ) , .B ( Rx_link_in[11] ) , .ZN ( n125 ) ) ;
INV_X1 U114 ( .A ( n145 ) , .ZN ( n88 ) ) ;
LOGIC1_X1 OPT_optlc_485 ( .Z ( optlc_net_13 ) ) ;
INV_X1 U116 ( .A ( n93 ) , .ZN ( n90 ) ) ;
INV_X1 U117 ( .A ( n93 ) , .ZN ( n94 ) ) ;
XNOR2_X1 U118 ( .A ( n127 ) , .B ( n126 ) , .ZN ( n140 ) ) ;
XNOR2_X1 U119 ( .A ( n129 ) , .B ( n128 ) , .ZN ( n133 ) ) ;
BUF_X1 OPT_copt_h_inst_494 ( .A ( n1 ) , .Z ( copt_net_14 ) ) ;
NAND4_X1 U121 ( .A1 ( n143 ) , .A2 ( n140 ) , .A3 ( n141 ) , .A4 ( n142 ) , 
    .ZN ( n92 ) ) ;
XNOR2_X1 U122 ( .A ( n131 ) , .B ( n130 ) , .ZN ( n132 ) ) ;
XNOR2_X1 U123 ( .A ( n133 ) , .B ( n132 ) , .ZN ( n142 ) ) ;
NOR2_X1 U124 ( .A1 ( n94 ) , .A2 ( n149 ) , .ZN ( Rx_data[6] ) ) ;
AND4_X1 U125 ( .A1 ( n76 ) , .A2 ( n143 ) , .A3 ( n140 ) , .A4 ( n141 ) , 
    .ZN ( n93 ) ) ;
AND3_X1 U126 ( .A1 ( n140 ) , .A2 ( n76 ) , .A3 ( n143 ) , .ZN ( n139 ) ) ;
XNOR2_X1 U127 ( .A ( Rx_link_in[7] ) , .B ( Rx_link_in[9] ) , .ZN ( n123 ) ) ;
XNOR2_X1 U128 ( .A ( Rx_link_in[6] ) , .B ( Rx_link_in[5] ) , .ZN ( n129 ) ) ;
XNOR2_X1 U129 ( .A ( Rx_link_in[8] ) , .B ( Rx_link_in[10] ) , .ZN ( n128 ) ) ;
INV_X8 CTS_cts_inv_96413 ( .A ( ctsbuf_net_39 ) , .ZN ( ctsbuf_net_17 ) ) ;
NAND2_X1 U131 ( .A1 ( n121 ) , .A2 ( n120 ) , .ZN ( n143 ) ) ;
INV_X2 CTS_cts_inv_97414 ( .A ( ctsbuf_net_39 ) , .ZN ( ctsbuf_net_28 ) ) ;
INV_X8 CTS_cts_inv_102419 ( .A ( \TX0/net115 ) , .ZN ( ctsbuf_net_39 ) ) ;
NOR2_X1 U134 ( .A1 ( \RX0/current_state[1] ) , .A2 ( n102 ) , .ZN ( n141 ) ) ;
NOR2_X1 U135 ( .A1 ( \RX0/current_state[1] ) , .A2 ( n139 ) , 
    .ZN ( Rx_error ) ) ;
XNOR2_X2 U136 ( .A ( \TX0/tx_data_reg[7] ) , .B ( n108 ) , .ZN ( n169 ) ) ;
NOR2_X1 U137 ( .A1 ( n136 ) , .A2 ( n135 ) , .ZN ( n137 ) ) ;
INV_X1 U138 ( .A ( Rx_link_in[12] ) , .ZN ( n151 ) ) ;
INV_X1 U139 ( .A ( Rx_link_in[13] ) , .ZN ( n152 ) ) ;
INV_X1 U140 ( .A ( Rx_link_in[14] ) , .ZN ( n153 ) ) ;
INV_X1 U141 ( .A ( Rx_link_in[5] ) , .ZN ( n144 ) ) ;
INV_X1 U142 ( .A ( Rx_link_in[9] ) , .ZN ( n148 ) ) ;
XNOR2_X1 U143 ( .A ( n125 ) , .B ( n124 ) , .ZN ( n126 ) ) ;
XNOR2_X1 U144 ( .A ( Rx_link_in[13] ) , .B ( Rx_link_in[2] ) , .ZN ( n124 ) ) ;
XNOR2_X1 U145 ( .A ( n122 ) , .B ( n123 ) , .ZN ( n127 ) ) ;
XNOR2_X1 U146 ( .A ( Rx_link_in[13] ) , .B ( Rx_link_in[1] ) , .ZN ( n130 ) ) ;
XNOR2_X1 U147 ( .A ( Rx_link_in[7] ) , .B ( Rx_link_in[12] ) , .ZN ( n131 ) ) ;
XNOR2_X1 U148 ( .A ( n123 ) , .B ( n113 ) , .ZN ( n116 ) ) ;
XNOR2_X1 U149 ( .A ( n112 ) , .B ( Rx_link_in[12] ) , .ZN ( n113 ) ) ;
INV_X1 U150 ( .A ( Rx_link_in[0] ) , .ZN ( n112 ) ) ;
XNOR2_X1 U151 ( .A ( n110 ) , .B ( Rx_link_in[14] ) , .ZN ( n111 ) ) ;
INV_X1 U152 ( .A ( Rx_link_in[3] ) , .ZN ( n110 ) ) ;
XNOR2_X1 U153 ( .A ( n109 ) , .B ( n129 ) , .ZN ( n114 ) ) ;
INV_X1 U154 ( .A ( Rx_link_in[10] ) , .ZN ( n149 ) ) ;
XNOR2_X1 U155 ( .A ( n128 ) , .B ( n111 ) , .ZN ( n115 ) ) ;
INV_X1 U156 ( .A ( Rx_link_in[6] ) , .ZN ( n145 ) ) ;
INV_X1 U157 ( .A ( n114 ) , .ZN ( n119 ) ) ;
INV_X1 U158 ( .A ( n147 ) , .ZN ( n106 ) ) ;
INV_X1 U159 ( .A ( Rx_link_in[7] ) , .ZN ( n146 ) ) ;
INV_X1 U160 ( .A ( n116 ) , .ZN ( n117 ) ) ;
INV_X1 U161 ( .A ( Rx_link_in[8] ) , .ZN ( n147 ) ) ;
NOR4_X1 U162 ( .A1 ( n134 ) , .A2 ( \RX0/current_state[1] ) , .A3 ( n88 ) , 
    .A4 ( n106 ) , .ZN ( n138 ) ) ;
XNOR2_X1 U163 ( .A ( Rx_link_in[8] ) , .B ( Rx_link_in[6] ) , .ZN ( n122 ) ) ;
INV_X1 U164 ( .A ( n115 ) , .ZN ( n118 ) ) ;
NOR2_X1 U165 ( .A1 ( n90 ) , .A2 ( n153 ) , .ZN ( Rx_data[10] ) ) ;
NOR2_X1 U166 ( .A1 ( n94 ) , .A2 ( n152 ) , .ZN ( Rx_data[9] ) ) ;
NOR2_X1 U167 ( .A1 ( n90 ) , .A2 ( n151 ) , .ZN ( Rx_data[8] ) ) ;
NOR2_X1 U168 ( .A1 ( n94 ) , .A2 ( n150 ) , .ZN ( Rx_data[7] ) ) ;
NOR2_X1 U169 ( .A1 ( n92 ) , .A2 ( n148 ) , .ZN ( Rx_data[5] ) ) ;
NOR2_X1 U170 ( .A1 ( n92 ) , .A2 ( n147 ) , .ZN ( Rx_data[4] ) ) ;
NOR2_X1 U171 ( .A1 ( n92 ) , .A2 ( n146 ) , .ZN ( Rx_data[3] ) ) ;
NOR2_X1 U172 ( .A1 ( n92 ) , .A2 ( n145 ) , .ZN ( Rx_data[2] ) ) ;
NOR2_X1 U173 ( .A1 ( n92 ) , .A2 ( n144 ) , .ZN ( Rx_data[1] ) ) ;
NOR2_X1 U174 ( .A1 ( n92 ) , .A2 ( n91 ) , .ZN ( Rx_data[0] ) ) ;
NAND3_X1 U175 ( .A1 ( n114 ) , .A2 ( n115 ) , .A3 ( n116 ) , .ZN ( n121 ) ) ;
NAND3_X1 U176 ( .A1 ( n119 ) , .A2 ( n118 ) , .A3 ( n117 ) , .ZN ( n120 ) ) ;
NAND2_X1 U177 ( .A1 ( n81 ) , .A2 ( n102 ) , .ZN ( n134 ) ) ;
NAND4_X1 U178 ( .A1 ( n86 ) , .A2 ( n80 ) , .A3 ( Rx_link_in[7] ) , 
    .A4 ( Rx_link_in[14] ) , .ZN ( n136 ) ) ;
NAND4_X1 U179 ( .A1 ( n84 ) , .A2 ( n83 ) , .A3 ( n85 ) , 
    .A4 ( Rx_link_in[4] ) , .ZN ( n135 ) ) ;
AND2_X1 U180 ( .A1 ( copt_net_17 ) , .A2 ( Tx_start ) , 
    .ZN ( \TX0/next_state[0] ) ) ;
NAND2_X1 U181 ( .A1 ( PLACE_HFSNET_3 ) , .A2 ( PLACE_HFSNET_2 ) , 
    .ZN ( Tx_busy ) ) ;
XOR2_X2 U182 ( .A ( n101 ) , .B ( \TX0/tx_data_reg[1] ) , .Z ( n158 ) ) ;
XOR2_X2 U183 ( .A ( n98 ) , .B ( n169 ) , .Z ( n155 ) ) ;
XOR2_X1 U184 ( .A ( n97 ) , .B ( \TX0/tx_data_reg[5] ) , .Z ( n166 ) ) ;
XNOR2_X2 U185 ( .A ( n155 ) , .B ( n166 ) , .ZN ( n157 ) ) ;
NOR2_X1 U186 ( .A1 ( n157 ) , .A2 ( n158 ) , .ZN ( n156 ) ) ;
AOI211_X1 U187 ( .C1 ( n158 ) , .C2 ( n157 ) , .A ( n173 ) , .B ( n156 ) , 
    .ZN ( Tx_link_out[0] ) ) ;
OAI21_X1 U188 ( .B1 ( n9 ) , .B2 ( n173 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[10] ) ) ;
OAI21_X1 U189 ( .B1 ( n173 ) , .B2 ( n100 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[11] ) ) ;
OAI21_X1 U190 ( .B1 ( n173 ) , .B2 ( n98 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[12] ) ) ;
OAI21_X1 U191 ( .B1 ( n12 ) , .B2 ( n173 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[13] ) ) ;
OAI21_X1 U192 ( .B1 ( n13 ) , .B2 ( n173 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[14] ) ) ;
XOR2_X1 U193 ( .A ( n12 ) , .B ( n98 ) , .Z ( n160 ) ) ;
XOR2_X1 U194 ( .A ( n99 ) , .B ( n9 ) , .Z ( n159 ) ) ;
XNOR2_X1 U195 ( .A ( n158 ) , .B ( n159 ) , .ZN ( n170 ) ) ;
XNOR2_X2 U196 ( .A ( n170 ) , .B ( n160 ) , .ZN ( n161 ) ) ;
XNOR2_X2 U197 ( .A ( n161 ) , .B ( n97 ) , .ZN ( n162 ) ) ;
OAI21_X1 U198 ( .B1 ( n162 ) , .B2 ( PLACE_HFSNET_2 ) , 
    .A ( PLACE_HFSNET_3 ) , .ZN ( Tx_link_out[1] ) ) ;
XNOR2_X1 U199 ( .A ( n13 ) , .B ( n100 ) , .ZN ( n164 ) ) ;
XOR2_X1 U200 ( .A ( n99 ) , .B ( \TX0/tx_data_reg[2] ) , .Z ( n163 ) ) ;
XNOR2_X1 U201 ( .A ( n164 ) , .B ( n163 ) , .ZN ( n165 ) ) ;
XNOR2_X1 U202 ( .A ( n12 ) , .B ( n165 ) , .ZN ( n167 ) ) ;
XNOR2_X1 U203 ( .A ( n167 ) , .B ( n166 ) , .ZN ( n168 ) ) ;
OAI21_X1 U204 ( .B1 ( n173 ) , .B2 ( n168 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[2] ) ) ;
XNOR2_X1 U205 ( .A ( n13 ) , .B ( n169 ) , .ZN ( n171 ) ) ;
XNOR2_X1 U206 ( .A ( n171 ) , .B ( n170 ) , .ZN ( n172 ) ) ;
OAI21_X1 U207 ( .B1 ( PLACE_HFSNET_2 ) , .B2 ( n172 ) , 
    .A ( PLACE_HFSNET_3 ) , .ZN ( Tx_link_out[3] ) ) ;
OAI21_X1 U208 ( .B1 ( PLACE_HFSNET_2 ) , .B2 ( n108 ) , 
    .A ( PLACE_HFSNET_3 ) , .ZN ( Tx_link_out[4] ) ) ;
OAI21_X1 U209 ( .B1 ( PLACE_HFSNET_2 ) , .B2 ( n103 ) , 
    .A ( PLACE_HFSNET_3 ) , .ZN ( Tx_link_out[5] ) ) ;
NOR2_X1 U210 ( .A1 ( PLACE_HFSNET_2 ) , .A2 ( n101 ) , 
    .ZN ( Tx_link_out[6] ) ) ;
OAI21_X1 U211 ( .B1 ( PLACE_HFSNET_2 ) , .B2 ( n97 ) , .A ( PLACE_HFSNET_3 ) , 
    .ZN ( Tx_link_out[7] ) ) ;
NOR2_X1 U212 ( .A1 ( PLACE_HFSNET_2 ) , .A2 ( n99 ) , .ZN ( Tx_link_out[8] ) ) ;
OAI21_X1 U213 ( .B1 ( n173 ) , .B2 ( n104 ) , .A ( n1 ) , 
    .ZN ( Tx_link_out[9] ) ) ;
CLKGATETST_X1 \TX0/clk_gate_tx_data_reg_reg/latch ( .CK ( clk ) , 
    .E ( \TX0/next_state[0] ) , .SE ( optlc_net_12 ) , .GCK ( \TX0/net115 ) ) ;
BUF_X1 PLACE_HFSBUF_74_0 ( .A ( rst_n ) , .Z ( PLACE_HFSNET_0 ) ) ;
BUF_X1 PLACE_HFSBUF_26_1 ( .A ( rst_n ) , .Z ( PLACE_HFSNET_1 ) ) ;
BUF_X1 PLACE_HFSBUF_111_2 ( .A ( n173 ) , .Z ( PLACE_HFSNET_2 ) ) ;
BUF_X1 PLACE_HFSBUF_32_3 ( .A ( n1 ) , .Z ( PLACE_HFSNET_3 ) ) ;
INV_X2 CTS_cts_inv_112429 ( .A ( ctsbuf_net_511 ) , .ZN ( ctsbuf_net_410 ) ) ;
INV_X2 CTS_cts_inv_117434 ( .A ( clk ) , .ZN ( ctsbuf_net_511 ) ) ;
BUF_X16 OPT_copt_h_inst_495 ( .A ( n79 ) , .Z ( copt_net_15 ) ) ;
BUF_X8 OPT_copt_h_inst_496 ( .A ( \RX0/current_state[0] ) , 
    .Z ( copt_net_16 ) ) ;
BUF_X16 OPT_copt_h_inst_497 ( .A ( copt_net_18 ) , .Z ( copt_net_17 ) ) ;
CLKBUF_X1 OPT_copt_h_inst_498 ( .A ( n2 ) , .Z ( copt_net_18 ) ) ;
BUF_X1 OPT_copt_h_inst_499 ( .A ( \TX0/current_state[1] ) , 
    .Z ( copt_net_19 ) ) ;
endmodule


