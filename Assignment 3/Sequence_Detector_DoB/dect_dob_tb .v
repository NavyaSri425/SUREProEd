`timescale 1ns / 1ps
module dect_dob_tb;
reg clk;
reg reset;
reg i_seq;
wire detected;
//parent module initialisation
dect_dob uut(
    .clk          (clk),
    .reset      (reset),
    .i_seq      (i_seq),
    .detected (detected));
initial begin
    forever #5 clk = ~clk;
end
always @(posedge clk) begin
    if (reset) begin
        i_seq <= 1'b0;
    end else begin
        i_seq <= $random;   //for generating of random sequence only if reset=0
    end
    end
initial begin
    clk = 0;
    reset = 1;
    #20;
    reset = 0;  
    #1000;
    $finish;
 end
endmodule
