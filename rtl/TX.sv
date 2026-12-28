module TX (
    input wire Tx_start,
    input wire clk,
    input wire rst_n,
    input wire [10:0] Tx_data,
    output reg Tx_busy,
    output reg [14:0] Tx_link_out
);
    localparam [1:0] TX_IDLE    = 2'b00,
                     TX_HDR     = 2'b01,
                     TX_PAYLOAD = 2'b10;

    reg [1:0]  current_state, next_state;
    reg [10:0] tx_data_reg;
    wire [3:0] Parity;

    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            current_state <= TX_IDLE;
            tx_data_reg   <= 11'h000;
        end
        else begin
            current_state <= next_state;
            if ((current_state == TX_IDLE || current_state == TX_PAYLOAD) && Tx_start) begin
                tx_data_reg <= Tx_data;
            end
        end
    end

    assign Parity[0] = tx_data_reg[0]^tx_data_reg[1]^tx_data_reg[2]^tx_data_reg[3]^tx_data_reg[5]^tx_data_reg[7]^tx_data_reg[8] ;
    assign Parity[1] = tx_data_reg[1]^tx_data_reg[2]^tx_data_reg[3]^tx_data_reg[4]^tx_data_reg[6]^tx_data_reg[8]^tx_data_reg[9] ;
    assign Parity[2] = tx_data_reg[2]^tx_data_reg[3]^tx_data_reg[4]^tx_data_reg[5]^tx_data_reg[7]^tx_data_reg[9]^tx_data_reg[10] ;
    assign Parity[3] = tx_data_reg[0]^tx_data_reg[1]^tx_data_reg[2]^tx_data_reg[4]^tx_data_reg[6]^tx_data_reg[7]^tx_data_reg[10] ;

    localparam [10:0] Tx_data_HDR = 11'h7EB;
    localparam [3:0]  Parity_HDR = 4'hE;
 

    always @(*) begin
        next_state  = current_state;
        Tx_link_out = 15'h0000;
        Tx_busy     = 1'b0;
        //tx_data_reg = 11'h000;
        case (current_state)
        TX_IDLE : begin
            if(Tx_start == 1'b0) begin
                next_state  = TX_IDLE;
                Tx_link_out = 15'h0000;
                Tx_busy     = 1'b0;
            end else if (Tx_start == 1'b1) begin
                next_state = TX_HDR;
                //tx_data_reg = Tx_data;
            end
        end
        TX_HDR : begin
            Tx_busy = 1'b1;
            Tx_link_out = {Tx_data_HDR[10:0], Parity_HDR[3:0]};
            next_state = TX_PAYLOAD;
        end
        TX_PAYLOAD : begin
            Tx_link_out = {tx_data_reg[10:0], Parity[3:0]};
            Tx_busy = 1'b1;
            if (Tx_start == 1'b0) begin
                next_state = TX_IDLE;
            end
            else if (Tx_start == 1'b1) begin
                next_state = TX_HDR;
                //tx_data_reg = Tx_data;
            end
        end
        default : next_state = TX_IDLE;
        endcase    
    end

endmodule