`timescale 1ns / 1ps
module bcd_conv (
    input  wire [7:0] bin_in,
    output wire [3:0] tens,
    output wire [3:0] ones
);

    assign tens = bin_in / 8'd10;
    assign ones = bin_in % 8'd10;

endmodule
