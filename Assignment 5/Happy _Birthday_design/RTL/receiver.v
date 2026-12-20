`timescale 1ns / 1ps
module receiver #(
    parameter integer NUM_DIG = 2
)(
    input  wire                   i_clk,
    input  wire                   i_rst,
    input  wire                   i_valid,    
    input  wire                   i_serial,
    output wire [NUM_DIG*7-1:0]   o_hit_count,
    output wire                   o_hit_count_valid
);
    wire       pattern_detected;
    wire [7:0] latched_hits;
    wire [3:0] bcd_tens;
    wire [3:0] bcd_ones;

    rx_detect inst_detector (
        .clk      (i_clk),
        .reset    (i_rst),
        .i_en     (i_valid),
        .i_seq    (i_serial),
        .detected (pattern_detected)
    );

    hit_counter_1s inst_counter (
        .i_clk             (i_clk),
        .i_rst             (i_rst),
        .i_hit             (pattern_detected),
        .o_latched_count   (latched_hits),
        .o_hit_count_valid (o_hit_count_valid)
    );
    bcd_conv inst_bcd (
        .bin_in (latched_hits),
        .tens   (bcd_tens),
        .ones   (bcd_ones)
    );
    bcd_to_7seg inst_seg_tens (
        .bcd (bcd_tens),
        .seg (o_hit_count[13:7])
    );

    bcd_to_7seg inst_seg_ones (
        .bcd (bcd_ones),
        .seg (o_hit_count[6:0])
    );
endmodule
