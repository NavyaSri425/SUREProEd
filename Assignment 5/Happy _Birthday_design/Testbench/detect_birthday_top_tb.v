`timescale 1ns / 1ps
module detect_birthday_top_tb;
    localparam integer NUM_DIG = 2;
    reg                  i_clk;
    reg                  i_rst;
    reg                  i_tx_ena_n;
    wire [NUM_DIG*7-1:0] o_hit_count;
    wire                 o_hit_count_valid;
//parent module Instantiate
    detect_birthday_top #(
        .NumDig (NUM_DIG)
    ) dut (
        .i_clk             (i_clk),
        .i_rst             (i_rst),
        .i_tx_ena_n        (i_tx_ena_n),
        .o_hit_count       (o_hit_count),
        .o_hit_count_valid (o_hit_count_valid)
    );

    // 10 kHz System Clock -> Period = 100 us = 100,000 ns (half-period = 50,000 ns)
    initial i_clk = 1'b0;
    always #50000 i_clk = ~i_clk;
    initial begin
        i_rst      = 1'b1;
        i_tx_ena_n = 1'b1;

        repeat (5) @(posedge i_clk);
        i_rst = 1'b0;
        @(posedge i_clk);
        i_tx_ena_n = 1'b0;
        repeat (21000) @(posedge i_clk);

        $display("------------------------------------------------------------");
        $display("Simulation complete at %0t ns.", $time);
        $finish;
    end
    always @(posedge i_clk) begin
        if (o_hit_count_valid) begin
            $display("[1-SEC UPDATE @ %0t ns] Latched Hits = %0d | BCD = %0d%0d | 7-Seg = %b_%b",
                     $time,
                     dut.u_rx.latched_hits,
                     dut.u_rx.bcd_tens,
                     dut.u_rx.bcd_ones,
                     o_hit_count[13:7],
                     o_hit_count[6:0]);

            // Expected 7-segment code for Nov 13 (1011_01101) is 20 -> 14'b1011011_0111111
            if (o_hit_count == 14'b1011011_0111111)
                $display("  -> PASS: 7-Segment matches expected count '20' (14'b1011011_0111111)");
            else
                $display("  -> NOTE: Displayed count is %0d%0d (check partial boundary word if interval 1)",
                         dut.u_rx.bcd_tens, dut.u_rx.bcd_ones);
        end
    end

endmodule
