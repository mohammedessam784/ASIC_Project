module RX (
    input wire clk,
    input wire rst_n,
    input wire [14:0] Rx_link_in,
    output reg [10:0] Rx_data,
    output reg Rx_valid,
    output reg Rx_error
);
  localparam [1:0] RX_WAIT_HDR = 2'b00, RX_PAYLOAD = 2'b01, RX_DROP_PAYLOAD = 2'b10;

  reg [1:0] current_state, next_state;
  wire [3:0] Parity;
  wire [3:0] S;
  wire [10:0] Recieved_Data;
  wire [3:0] Recieved_parity;
  wire word_err;

  assign Recieved_Data = Rx_link_in[14:4];
  assign Recieved_parity = Rx_link_in[3:0];

  assign Parity[0] = Recieved_Data[0]^Recieved_Data[1]^Recieved_Data[2]^Recieved_Data[3]^Recieved_Data[5]^Recieved_Data[7]^Recieved_Data[8] ;
  assign Parity[1] = Recieved_Data[1]^Recieved_Data[2]^Recieved_Data[3]^Recieved_Data[4]^Recieved_Data[6]^Recieved_Data[8]^Recieved_Data[9] ;
  assign Parity[2] = Recieved_Data[2]^Recieved_Data[3]^Recieved_Data[4]^Recieved_Data[5]^Recieved_Data[7]^Recieved_Data[9]^Recieved_Data[10] ;
  assign Parity[3] = Recieved_Data[0]^Recieved_Data[1]^Recieved_Data[2]^Recieved_Data[4]^Recieved_Data[6]^Recieved_Data[7]^Recieved_Data[10] ;

  assign S = Parity ^ Recieved_parity;
  assign word_err = (S != 4'b0000);

  always @(posedge clk, negedge rst_n) begin
    if (!rst_n) begin
      current_state <= RX_WAIT_HDR;
    end else begin
      current_state <= next_state;
    end
  end

  always @(*) begin
    next_state = current_state;
    Rx_error = 1'b0;
    Rx_valid = 1'b0;
    Rx_data = 11'h000;
    case (current_state)
      RX_WAIT_HDR: begin
        if (Rx_link_in == 15'h0000) begin
          next_state = RX_WAIT_HDR;
          Rx_error   = 1'b0;
          Rx_valid   = 1'b0;
        end else if (Recieved_Data == 11'h7EB && word_err == 1'b0) begin
          next_state = RX_PAYLOAD;
          Rx_error   = 1'b0;
          Rx_valid   = 1'b1;
        end else if (word_err == 1'b1) begin
          next_state = RX_DROP_PAYLOAD;
          Rx_error   = 1'b1;
          Rx_valid   = 1'b0;
        end
      end
      RX_PAYLOAD: begin
        if (word_err == 1'b0) begin
          Rx_data = Recieved_Data;
          Rx_valid = 1'b1;
          Rx_error = 1'b0;
          next_state = RX_WAIT_HDR;
        end else begin
          Rx_error   = 1'b1;
          Rx_valid   = 1'b0;
          next_state = RX_WAIT_HDR;
        end
      end
      RX_DROP_PAYLOAD:
      next_state = RX_WAIT_HDR;  // discard Payload if there is an error in the Header
      default: next_state = RX_WAIT_HDR;
    endcase
  end

endmodule
