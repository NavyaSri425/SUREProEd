`timescale 1ns / 1ps
module rx_detect(
    input  wire clk,
    input  wire reset,
    input  wire i_en,    
    input  wire i_seq,
    output reg  detected
);
    localparam s0 = 4'd0;
    localparam s1 = 4'd1;
    localparam s2 = 4'd2;
    localparam s3 = 4'd3;
    localparam s4 = 4'd4;
    localparam s5 = 4'd5;
    localparam s6 = 4'd6;
    localparam s7 = 4'd7;
    localparam s8 = 4'd8;

    reg [3:0] state;
    reg [3:0] next_state;

    // State register
    always @(posedge clk) begin
        if (reset)
            state <= s0;
        else if (i_en)
            state <= next_state;
    end

    // Next-state and Mealy output logic for 1011_01101 (overlapping)
    always @(*) begin
        detected   = 1'b0;
        next_state = s0;
         case (state)  
            s0 : next_state = (i_seq == 1'b1) ? s1 : s0;
            s1 : next_state = (i_seq == 1'b0) ? s2 : s1;
            s2 : next_state = (i_seq == 1'b1) ? s3 : s0;
            s3 : next_state = (i_seq == 1'b1) ? s4 : s2;
            s4 : next_state = (i_seq == 1'b0) ? s5 : s1;
            s5 : next_state = (i_seq == 1'b1) ? s6 : s0;
            s6 : next_state = (i_seq == 1'b1) ? s7 : s2;
            s7 : next_state = (i_seq == 1'b0) ? s8 : s1;
            s8 : begin
                if (i_seq) begin
                    detected   = i_en; // Pulse only while actively receiving
                    next_state = s6;   // Overlapping jump (matches prefix "101101")
                end else begin
                    detected   = 1'b0;
                    next_state = s0;
                end
            end
            default : next_state = s0;
        endcase
    end
endmodule
