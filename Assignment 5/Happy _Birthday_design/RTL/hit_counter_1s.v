`timescale 1ns / 1ps
// ONE SECOND HIT COUNTER & LATCH MODULE
module hit_counter_1s (
    input  wire       i_clk,
    input  wire       i_rst,
    input  wire       i_hit,
    output reg  [7:0] o_latched_count,
    output reg        o_hit_count_valid
);

    reg [13:0] sec_timer; // Counts 0 to 9999 (1 second at 10 kHz)
    reg [7:0]  curr_hits;

    always @(posedge i_clk) begin
        if (i_rst) begin
            sec_timer         <= 14'd0;
            curr_hits         <= 8'd0;
            o_latched_count   <= 8'd0;
            o_hit_count_valid <= 1'b0;
        end
        else if (sec_timer == 14'd9999) begin
            // 1-second boundary reached:
            // Latch total hits (including any hit on this final cycle) and reset counter
            o_latched_count   <= curr_hits + (i_hit ? 8'd1 : 8'd0);
            o_hit_count_valid <= 1'b1;
            curr_hits         <= 8'd0;
            sec_timer         <= 14'd0;
        end
        else begin
            sec_timer         <= sec_timer + 14'd1;
            o_hit_count_valid <= 1'b0;
            if (i_hit) begin
                curr_hits <= curr_hits + 8'd1;
            end
        end
    end

endmodule
