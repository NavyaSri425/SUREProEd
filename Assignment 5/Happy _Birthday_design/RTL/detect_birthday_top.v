`timescale 1ns / 1ps
module detect_birthday_top #(
    parameter integer NumDig = 2
)(
    input  wire                i_clk,            // 10 kHz system clock
    input  wire                i_rst,            // Active-high synchronous reset
    input  wire                i_tx_ena_n,       // Active-low transmit enable
    output wire [NumDig*7-1:0] o_hit_count,      // 7-segment display output
    output wire                o_hit_count_valid // 1-cycle valid pulse every 1 second
);
    wire serial_line;
    wire serial_valid;
    wire tx_done_unused;

    tx_gen u_tx (
        .clk      (i_clk),
        .rst      (i_rst),
        .tx_ena   (i_tx_ena_n),
        .tx_bit   (serial_line),
        .tx_valid (serial_valid),
        .tx_done  (tx_done_unused)
    );

    receiver #(
        .NUM_DIG (NumDig)
    ) u_rx (
        .i_clk             (i_clk),
        .i_rst             (i_rst),
        .i_valid           (serial_valid),
        .i_serial          (serial_line),
        .o_hit_count       (o_hit_count),
        .o_hit_count_valid (o_hit_count_valid)
    );
endmodule
