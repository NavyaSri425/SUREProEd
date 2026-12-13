`timescale 1ns / 1ps
module tb_pulse_generator;
reg clk;
reg reset;
wire pulse_out;
pulse_generator #(
 .pulse_duration (3),
 .pulse_period (5))
dut(.clk(clk),
    .reset(reset),                    //parent module instantiation
    .pulse_out(pulse_out));
initial begin
    clk  = 1'b0;   //initial value of clk is 0
    forever #10 clk = ~clk;
    end
initial begin
    reset = 1'b1;
    #20 ;
    
    reset = 1'b0;
    #1000;
    $stop;
    
end
endmodule
