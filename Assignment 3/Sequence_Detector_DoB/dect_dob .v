`timescale 1ns / 1ps
// Create Date: 17.12.2026 16:43:25
// Design Name: dect_dob
// Module Name: dect_dob
// Project Name: DoB sequence detector (eg:Nov 13) 
// Tool Versions: Vivado 2017.4
// Description: 
// Design a sequence detector, that detects your DoB in the input random bitstream.
// For example my birthday is on NOVEMBER 13, the sequence that I would detect is 1011_01101.
// Since months are 12, can be encoded in 4-bits
// Since max days are 31, can be encoded in 5-bits
// Using an FSM, 
//
//////////////////////////////////////////////////////////////////////////////////


module dect_dob(
    input clk,
    input reset,
    input i_seq,
    output reg detected
    );
    //next state decision logic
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
    
    //next state transition logic
    always @(posedge clk) begin
    if(reset)
        state <= s0;
    else
        state <= next_state;
    end
    always @(*) begin
    detected = 1'b0;
    next_state = s0;
    case(state)
        s0 : next_state = (i_seq == 1'b1) ? s1 : s0;
        s1 : next_state = (i_seq == 1'b0) ? s2 : s1;
        s2 : next_state = (i_seq == 1'b1) ? s3 : s0;
        s3 : next_state = (i_seq == 1'b1) ? s4 : s2;
        s4 : next_state = (i_seq == 1'b0) ? s5 : s1;
        s5 : next_state = (i_seq == 1'b1) ? s6 : s0;
        s6 : next_state = (i_seq == 1'b1) ? s7 : s2;
        s7 : next_state = (i_seq == 1'b0) ? s8 : s1;
       // s8 : next_state = (i_seq == 1'b1) ? s6 : s0;
       s8 : begin
            if (i_seq == 1'b1)begin
                detected = 1'b1;
                next_state = s6;  //for overlapping
               // next_state = s0;  // for non-overlapping sequence
            end else begin
                detected = 1'b0;
                next_state = s0;
                end
           end
     default : next_state = s0;
     endcase
  end
endmodule
