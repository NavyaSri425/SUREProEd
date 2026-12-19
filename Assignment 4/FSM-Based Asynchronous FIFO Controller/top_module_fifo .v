module top_module_fifo(
    input clkA,
    input clkB,
    input reset,
    output [31:0] read_count,
    output [31:0 ] error_count

    );
    
    wire fifo_full;
    wire fifo_empty;
    wire write_en;
    wire [7:0] write_data;
    wire read_en;
    wire [7:0] read_data;
    
    main_fifo inst(
        .clkA(clkA),
        .clkB(clkB),
        .reset(reset),
        .read_count(read_count),
        .error_count(error_count),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty),
        .write_en(write_en),
        .write_data(write_data),
        .read_en(read_en),
        .read_data(read_data)
        );
        
   fifo_async inst2(
        .write_clk(clkA),
        .read_clk(clkB),
        .write_reset(reset),
        .read_reset(reset),
        .fifo_full(fifo_full),
        .fifo_empty(fifo_empty),
        .write_en(write_en),
        .read_en(read_en),
        .write_data(write_data),
        .read_data(read_data));
        
endmodule
