`timescale 1ns / 1ps

module main_fifo (
    input wire clkA,   //write clk
    input wire clkB,   //read clk
    input wire reset,  //reset both operations

    input wire fifo_full,  //when fifo is full it cannot accept data to store
    input wire fifo_empty, // when fifo is empty,there is no data available to read

    output reg write_en,
    output reg [7:0] write_data,

    output reg read_en,
    input wire [7:0] read_data,

    output reg [31:0] read_count,
    output reg [31:0] error_count
);

    // WRITE FSM states
    localparam W_IDLE  = 1'b0;
    localparam W_WRITE = 1'b1;

    reg write_state;
    reg write_next_state;

    // READ FSM states
    localparam R_IDLE = 1'b0;
    localparam R_READ = 1'b1;

    reg read_state;
    reg read_next_state;

    reg [7:0] expected_data;

    // WRITE FSM next-state logic
    always @(*) begin
        write_next_state = write_state;
        write_en = 1'b0;

        case(write_state)

            W_IDLE: begin
                if(!fifo_full)
                    write_next_state = W_WRITE;
            end

            W_WRITE: begin
                if(!fifo_full) begin
                    write_en = 1'b1;
                    write_next_state = W_IDLE;
                end
            end

            default: begin
                write_next_state = W_IDLE;
            end

        endcase
    end

    // WRITE FSM sequential logic
    always @(posedge clkA or posedge reset) begin
        if(reset) begin
            write_state <= W_IDLE;
            write_data <= 8'h00;
        end
        else begin
            write_state <= write_next_state;

            if(write_en && !fifo_full) begin
                if(write_data == 8'h03)
                    write_data <= 8'h00;
                else
                    write_data <= write_data + 1'b1;
            end
        end
    end

    // READ FSM next-state logic
    always @(*) begin
        read_next_state = read_state;
        read_en = 1'b0;

        case(read_state)

            R_IDLE: begin
                if(!fifo_empty)
                    read_next_state = R_READ;
            end

            R_READ: begin
                if(!fifo_empty) begin
                    read_en = 1'b1;
                    read_next_state = R_READ;
                end
                else begin
                    read_next_state = R_IDLE;
                end
            end

            default: begin
                read_next_state = R_IDLE;
            end

        endcase
    end

    // READ FSM sequential logic
    always @(posedge clkB or posedge reset) begin
        if(reset) begin
            read_state <= R_IDLE;
            expected_data <= 8'h00;
            read_count <= 0;
            error_count <= 0;
        end
        else begin
            read_state <= read_next_state;

            if(read_en && !fifo_empty) begin
                read_count <= read_count + 1'b1;

                if(read_data !== expected_data)
                    error_count <= error_count + 1'b1;

                if(expected_data == 8'h03)
                    expected_data <= 8'h00;
                else
                    expected_data <= expected_data + 1'b1;
            end
        end
    end

endmodule 
    localparam w_en = 1'b0;
    localparam 
endmodule */
