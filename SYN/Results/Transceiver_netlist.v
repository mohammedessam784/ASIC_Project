
module Transceiver ( clk, rst_n, Tx_start, Tx_data, Tx_busy, Tx_link_out, 
        Rx_link_in, Rx_data, Rx_valid, Rx_error );
  input [10:0] Tx_data;
  output [14:0] Tx_link_out;
  input [14:0] Rx_link_in;
  output [10:0] Rx_data;
  input clk, rst_n, Tx_start;
  output Tx_busy, Rx_valid, Rx_error;
  wire   \TX0/net115 , \TX0/next_state[0] , \TX0/tx_data_reg[1] ,
         \TX0/tx_data_reg[2] , \TX0/tx_data_reg[5] , \TX0/tx_data_reg[7] ,
         \TX0/current_state[1] , \RX0/current_state[0] ,
         \RX0/current_state[1] , n1, n2, n9, n12, n13, n76, n78, n79, n80, n81,
         n82, n83, n84, n85, n86, n87, n88, n89, n90, n91, n92, n93, n94, n95,
         n96, n97, n98, n99, n100, n101, n102, n103, n104, n105, n106, n107,
         n108, n109, n110, n111, n112, n113, n114, n115, n116, n117, n118,
         n119, n120, n121, n122, n123, n124, n125, n126, n127, n128, n129,
         n130, n131, n132, n133, n134, n135, n136, n137, n138, n139, n140,
         n141, n142, n143, n144, n145, n146, n147, n148, n149, n150, n151,
         n152, n153, n155, n156, n157, n158, n159, n160, n161, n162, n163,
         n164, n165, n166, n167, n168, n169, n170, n171, n172, n173;

  DFFR_X1 \TX0/current_state_reg[0]  ( .D(\TX0/next_state[0] ), .CK(clk), .RN(
        rst_n), .QN(n2) );
  DFFS_X1 \TX0/current_state_reg[1]  ( .D(n1), .CK(clk), .SN(rst_n), .QN(
        \TX0/current_state[1] ) );
  DFFR_X1 \TX0/tx_data_reg_reg[0]  ( .D(Tx_data[0]), .CK(\TX0/net115 ), .RN(
        rst_n), .QN(n108) );
  DFFR_X1 \TX0/tx_data_reg_reg[1]  ( .D(Tx_data[1]), .CK(\TX0/net115 ), .RN(
        rst_n), .Q(\TX0/tx_data_reg[1] ), .QN(n103) );
  DFFR_X1 \TX0/tx_data_reg_reg[2]  ( .D(Tx_data[2]), .CK(\TX0/net115 ), .RN(
        rst_n), .Q(\TX0/tx_data_reg[2] ), .QN(n101) );
  DFFR_X1 \TX0/tx_data_reg_reg[3]  ( .D(Tx_data[3]), .CK(\TX0/net115 ), .RN(
        rst_n), .QN(n97) );
  DFFR_X1 \TX0/tx_data_reg_reg[4]  ( .D(Tx_data[4]), .CK(\TX0/net115 ), .RN(
        rst_n), .QN(n99) );
  DFFR_X1 \TX0/tx_data_reg_reg[5]  ( .D(Tx_data[5]), .CK(\TX0/net115 ), .RN(
        rst_n), .Q(\TX0/tx_data_reg[5] ), .QN(n104) );
  DFFR_X1 \TX0/tx_data_reg_reg[6]  ( .D(Tx_data[6]), .CK(\TX0/net115 ), .RN(
        rst_n), .QN(n9) );
  DFFR_X1 \TX0/tx_data_reg_reg[7]  ( .D(Tx_data[7]), .CK(\TX0/net115 ), .RN(
        rst_n), .Q(\TX0/tx_data_reg[7] ), .QN(n100) );
  DFFR_X1 \TX0/tx_data_reg_reg[8]  ( .D(Tx_data[8]), .CK(\TX0/net115 ), .RN(
        rst_n), .QN(n98) );
  DFFR_X1 \TX0/tx_data_reg_reg[9]  ( .D(Tx_data[9]), .CK(\TX0/net115 ), .RN(
        rst_n), .QN(n12) );
  DFFR_X1 \TX0/tx_data_reg_reg[10]  ( .D(Tx_data[10]), .CK(\TX0/net115 ), .RN(
        rst_n), .QN(n13) );
  DFFS_X1 \RX0/current_state_reg[0]  ( .D(n87), .CK(clk), .SN(rst_n), .Q(n102), 
        .QN(\RX0/current_state[0] ) );
  SDFFS_X1 \RX0/current_state_reg[1]  ( .D(1'b1), .SI(\RX0/current_state[0] ), 
        .SE(Rx_error), .CK(clk), .SN(rst_n), .QN(\RX0/current_state[1] ) );
  NAND2_X1 U95 ( .A1(n2), .A2(\TX0/current_state[1] ), .ZN(n173) );
  XNOR2_X1 U96 ( .A(n133), .B(n132), .ZN(n76) );
  INV_X1 U97 ( .A(Rx_link_in[4]), .ZN(n91) );
  AND2_X1 U98 ( .A1(n138), .A2(n137), .ZN(n79) );
  OR2_X1 U99 ( .A1(n2), .A2(\TX0/current_state[1] ), .ZN(n1) );
  CLKBUF_X1 U100 ( .A(Rx_link_in[7]), .Z(n82) );
  XNOR2_X1 U102 ( .A(n78), .B(Rx_link_in[4]), .ZN(n109) );
  INV_X1 U103 ( .A(Rx_link_in[11]), .ZN(n78) );
  NAND2_X1 U104 ( .A1(n87), .A2(n90), .ZN(Rx_valid) );
  NAND2_X1 U105 ( .A1(n139), .A2(n79), .ZN(n87) );
  INV_X1 U106 ( .A(n150), .ZN(n80) );
  INV_X1 U107 ( .A(n148), .ZN(n81) );
  INV_X1 U108 ( .A(n144), .ZN(n83) );
  INV_X1 U109 ( .A(n149), .ZN(n84) );
  INV_X1 U110 ( .A(n152), .ZN(n85) );
  INV_X1 U111 ( .A(n151), .ZN(n86) );
  INV_X1 U112 ( .A(Rx_link_in[11]), .ZN(n150) );
  XNOR2_X1 U113 ( .A(Rx_link_in[11]), .B(Rx_link_in[14]), .ZN(n125) );
  INV_X1 U114 ( .A(n145), .ZN(n88) );
  INV_X1 U115 ( .A(n95), .ZN(n89) );
  INV_X1 U116 ( .A(n93), .ZN(n90) );
  INV_X1 U117 ( .A(n93), .ZN(n94) );
  XNOR2_X1 U118 ( .A(n127), .B(n126), .ZN(n140) );
  XNOR2_X1 U119 ( .A(n129), .B(n128), .ZN(n133) );
  INV_X1 U120 ( .A(n92), .ZN(n95) );
  NAND4_X1 U121 ( .A1(n143), .A2(n140), .A3(n141), .A4(n142), .ZN(n92) );
  XNOR2_X1 U122 ( .A(n131), .B(n130), .ZN(n132) );
  XNOR2_X1 U123 ( .A(n133), .B(n132), .ZN(n142) );
  NOR2_X1 U124 ( .A1(n94), .A2(n149), .ZN(Rx_data[6]) );
  AND4_X2 U125 ( .A1(n76), .A2(n143), .A3(n140), .A4(n141), .ZN(n93) );
  AND3_X1 U126 ( .A1(n140), .A2(n76), .A3(n143), .ZN(n139) );
  XNOR2_X2 U127 ( .A(Rx_link_in[7]), .B(Rx_link_in[9]), .ZN(n123) );
  XNOR2_X2 U128 ( .A(Rx_link_in[6]), .B(Rx_link_in[5]), .ZN(n129) );
  XNOR2_X2 U129 ( .A(Rx_link_in[8]), .B(Rx_link_in[10]), .ZN(n128) );
  INV_X1 U130 ( .A(n95), .ZN(n96) );
  NAND2_X1 U131 ( .A1(n121), .A2(n120), .ZN(n143) );
  CLKBUF_X1 U132 ( .A(n158), .Z(n107) );
  CLKBUF_X1 U133 ( .A(Rx_link_in[14]), .Z(n105) );
  NOR2_X1 U134 ( .A1(\RX0/current_state[1] ), .A2(n102), .ZN(n141) );
  NOR2_X1 U135 ( .A1(\RX0/current_state[1] ), .A2(n139), .ZN(Rx_error) );
  XNOR2_X1 U136 ( .A(\TX0/tx_data_reg[7] ), .B(n108), .ZN(n169) );
  NOR2_X1 U137 ( .A1(n136), .A2(n135), .ZN(n137) );
  INV_X1 U138 ( .A(Rx_link_in[12]), .ZN(n151) );
  INV_X1 U139 ( .A(Rx_link_in[13]), .ZN(n152) );
  INV_X1 U140 ( .A(n105), .ZN(n153) );
  INV_X1 U141 ( .A(Rx_link_in[5]), .ZN(n144) );
  INV_X1 U142 ( .A(Rx_link_in[9]), .ZN(n148) );
  XNOR2_X1 U143 ( .A(n125), .B(n124), .ZN(n126) );
  XNOR2_X1 U144 ( .A(Rx_link_in[13]), .B(Rx_link_in[2]), .ZN(n124) );
  XNOR2_X1 U145 ( .A(n122), .B(n123), .ZN(n127) );
  XNOR2_X1 U146 ( .A(Rx_link_in[13]), .B(Rx_link_in[1]), .ZN(n130) );
  XNOR2_X1 U147 ( .A(Rx_link_in[7]), .B(Rx_link_in[12]), .ZN(n131) );
  XNOR2_X1 U148 ( .A(n123), .B(n113), .ZN(n116) );
  XNOR2_X1 U149 ( .A(n112), .B(Rx_link_in[12]), .ZN(n113) );
  INV_X1 U150 ( .A(Rx_link_in[0]), .ZN(n112) );
  XNOR2_X1 U151 ( .A(n110), .B(Rx_link_in[14]), .ZN(n111) );
  INV_X1 U152 ( .A(Rx_link_in[3]), .ZN(n110) );
  XNOR2_X1 U153 ( .A(n109), .B(n129), .ZN(n114) );
  INV_X1 U154 ( .A(Rx_link_in[10]), .ZN(n149) );
  XNOR2_X1 U155 ( .A(n128), .B(n111), .ZN(n115) );
  INV_X1 U156 ( .A(Rx_link_in[6]), .ZN(n145) );
  INV_X1 U157 ( .A(n114), .ZN(n119) );
  INV_X1 U158 ( .A(n147), .ZN(n106) );
  INV_X1 U159 ( .A(n82), .ZN(n146) );
  INV_X1 U160 ( .A(n116), .ZN(n117) );
  INV_X1 U161 ( .A(Rx_link_in[8]), .ZN(n147) );
  NOR4_X1 U162 ( .A1(n134), .A2(\RX0/current_state[1] ), .A3(n88), .A4(n106), 
        .ZN(n138) );
  XNOR2_X1 U163 ( .A(Rx_link_in[8]), .B(Rx_link_in[6]), .ZN(n122) );
  INV_X1 U164 ( .A(n115), .ZN(n118) );
  NOR2_X1 U165 ( .A1(n90), .A2(n153), .ZN(Rx_data[10]) );
  NOR2_X1 U166 ( .A1(n94), .A2(n152), .ZN(Rx_data[9]) );
  NOR2_X1 U167 ( .A1(n90), .A2(n151), .ZN(Rx_data[8]) );
  NOR2_X1 U168 ( .A1(n94), .A2(n150), .ZN(Rx_data[7]) );
  NOR2_X1 U169 ( .A1(n96), .A2(n148), .ZN(Rx_data[5]) );
  NOR2_X1 U170 ( .A1(n89), .A2(n147), .ZN(Rx_data[4]) );
  NOR2_X1 U171 ( .A1(n89), .A2(n146), .ZN(Rx_data[3]) );
  NOR2_X1 U172 ( .A1(n89), .A2(n145), .ZN(Rx_data[2]) );
  NOR2_X1 U173 ( .A1(n96), .A2(n144), .ZN(Rx_data[1]) );
  NOR2_X1 U174 ( .A1(n96), .A2(n91), .ZN(Rx_data[0]) );
  NAND3_X1 U175 ( .A1(n114), .A2(n115), .A3(n116), .ZN(n121) );
  NAND3_X1 U176 ( .A1(n119), .A2(n118), .A3(n117), .ZN(n120) );
  NAND2_X1 U177 ( .A1(n81), .A2(n102), .ZN(n134) );
  NAND4_X1 U178 ( .A1(n86), .A2(n80), .A3(n82), .A4(n105), .ZN(n136) );
  NAND4_X1 U179 ( .A1(n84), .A2(n83), .A3(n85), .A4(Rx_link_in[4]), .ZN(n135)
         );
  AND2_X1 U180 ( .A1(n2), .A2(Tx_start), .ZN(\TX0/next_state[0] ) );
  NAND2_X1 U181 ( .A1(n1), .A2(n173), .ZN(Tx_busy) );
  XOR2_X1 U182 ( .A(n101), .B(\TX0/tx_data_reg[1] ), .Z(n158) );
  XOR2_X1 U183 ( .A(n98), .B(n169), .Z(n155) );
  XOR2_X1 U184 ( .A(n97), .B(\TX0/tx_data_reg[5] ), .Z(n166) );
  XNOR2_X1 U185 ( .A(n155), .B(n166), .ZN(n157) );
  NOR2_X1 U186 ( .A1(n107), .A2(n157), .ZN(n156) );
  AOI211_X1 U187 ( .C1(n107), .C2(n157), .A(n173), .B(n156), .ZN(
        Tx_link_out[0]) );
  OAI21_X1 U188 ( .B1(n9), .B2(n173), .A(n1), .ZN(Tx_link_out[10]) );
  OAI21_X1 U189 ( .B1(n173), .B2(n100), .A(n1), .ZN(Tx_link_out[11]) );
  OAI21_X1 U190 ( .B1(n173), .B2(n98), .A(n1), .ZN(Tx_link_out[12]) );
  OAI21_X1 U191 ( .B1(n12), .B2(n173), .A(n1), .ZN(Tx_link_out[13]) );
  OAI21_X1 U192 ( .B1(n13), .B2(n173), .A(n1), .ZN(Tx_link_out[14]) );
  XOR2_X1 U193 ( .A(n12), .B(n98), .Z(n160) );
  XOR2_X1 U194 ( .A(n99), .B(n9), .Z(n159) );
  XNOR2_X1 U195 ( .A(n159), .B(n158), .ZN(n170) );
  XNOR2_X1 U196 ( .A(n160), .B(n170), .ZN(n161) );
  XNOR2_X1 U197 ( .A(n161), .B(n97), .ZN(n162) );
  OAI21_X1 U198 ( .B1(n162), .B2(n173), .A(n1), .ZN(Tx_link_out[1]) );
  XNOR2_X1 U199 ( .A(n13), .B(n100), .ZN(n164) );
  XOR2_X1 U200 ( .A(n99), .B(\TX0/tx_data_reg[2] ), .Z(n163) );
  XNOR2_X1 U201 ( .A(n164), .B(n163), .ZN(n165) );
  XNOR2_X1 U202 ( .A(n12), .B(n165), .ZN(n167) );
  XNOR2_X1 U203 ( .A(n167), .B(n166), .ZN(n168) );
  OAI21_X1 U204 ( .B1(n173), .B2(n168), .A(n1), .ZN(Tx_link_out[2]) );
  XNOR2_X1 U205 ( .A(n13), .B(n169), .ZN(n171) );
  XNOR2_X1 U206 ( .A(n171), .B(n170), .ZN(n172) );
  OAI21_X1 U207 ( .B1(n173), .B2(n172), .A(n1), .ZN(Tx_link_out[3]) );
  OAI21_X1 U208 ( .B1(n173), .B2(n108), .A(n1), .ZN(Tx_link_out[4]) );
  OAI21_X1 U209 ( .B1(n173), .B2(n103), .A(n1), .ZN(Tx_link_out[5]) );
  NOR2_X1 U210 ( .A1(n173), .A2(n101), .ZN(Tx_link_out[6]) );
  OAI21_X1 U211 ( .B1(n173), .B2(n97), .A(n1), .ZN(Tx_link_out[7]) );
  NOR2_X1 U212 ( .A1(n173), .A2(n99), .ZN(Tx_link_out[8]) );
  OAI21_X1 U213 ( .B1(n173), .B2(n104), .A(n1), .ZN(Tx_link_out[9]) );
  CLKGATETST_X1 \TX0/clk_gate_tx_data_reg_reg/latch  ( .CK(clk), .E(
        \TX0/next_state[0] ), .SE(1'b0), .GCK(\TX0/net115 ) );
endmodule

