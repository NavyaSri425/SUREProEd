module pulse_generator #(
parameter pulse_duration = 3,
parameter pulse_period   = 5)
( input clk,
input reset,
output reg pulse_out);
integer count;
    always @(posedge clk) begin
    if(reset) begin
        count     = 1'b0;
        pulse_out = 1'b0 ;
    end else begin
        if(count < pulse_duration) begin
            pulse_out = 1'b1 ;
        end else begin
            pulse_out = 1'b0 ;
        end
        if ( count == pulse_period - 1 ) begin
            count = 1'b0;
        end else begin
            count = count + 1'b1;
        end
      end
    end
endmodule
