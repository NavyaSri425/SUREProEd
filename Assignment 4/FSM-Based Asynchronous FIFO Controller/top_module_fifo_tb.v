`timescale 1ns / 1ps

module tb_top_module_fifo;

    reg clkA;
    reg clkB;
    reg reset;

    wire [31:0] read_count;
    wire [31:0] error_count;

    wire fifo_full;
    wire fifo_empty;

    real period_A;
    real period_B;

    integer timeout_count;

    // DUT
    top_module_fifo DUT (
        .clkA(clkA),
        .clkB(clkB),
        .reset(reset),
        .read_count(read_count),
        .error_count(error_count)
    );

    assign fifo_full  = DUT.fifo_full;
    assign fifo_empty = DUT.fifo_empty;

    // Write clock generation
    initial begin
        clkA = 0;
        forever begin
            #(period_A);
            clkA = ~clkA;
        end
    end

    // Read clock generation
    initial begin
        clkB = 0;
        forever begin
            #(period_B);
            clkB = ~clkB;
        end
    end

    // Reset task
    task apply_reset;
    begin
        reset = 1'b1;
        repeat (5) @(negedge clkA);
        reset = 1'b0;
        repeat (5) @(negedge clkA);
    end
    endtask

    // Change clock frequencies safely
    task set_clocks;
        input real new_period_A;
        input real new_period_B;
    begin
        // Stop both clocks at LOW before changing periods
        @(negedge clkA);
        @(negedge clkB);

        reset = 1'b1;
        period_A = new_period_A;
        period_B = new_period_B;

        repeat (5) @(negedge clkA);
        reset = 1'b0;
        repeat (5) @(negedge clkA);
    end
    endtask

    // Wait until FIFO becomes full
    task wait_for_full;
    begin
        timeout_count = 0;

        while ((fifo_full !== 1'b1) &&
               (timeout_count < 1000)) begin
            @(negedge clkA);
            timeout_count = timeout_count + 1;
        end

        if (fifo_full === 1'b1)
            $display("PASS: FIFO FULL detected");
        else
            $display("FAIL: FIFO FULL timeout");
    end
    endtask

    // Wait until FIFO becomes empty
    task wait_for_empty;
    begin
        timeout_count = 0;

        while ((fifo_empty !== 1'b1) &&
               (timeout_count < 2000)) begin
            @(negedge clkB);
            timeout_count = timeout_count + 1;
        end

        if (fifo_empty === 1'b1)
            $display("PASS: FIFO EMPTY detected");
        else
            $display("FAIL: FIFO EMPTY timeout");
    end
    endtask

    // Monitor write transactions
    always @(posedge clkA) begin
        if (!reset && DUT.inst.write_en && !fifo_full) begin
            $display(
                "TIME=%0t | WRITE | DATA=%h | FULL=%b",
                $time, DUT.inst.write_data, fifo_full
            );
        end
    end

    // Monitor read transactions
    always @(posedge clkB) begin
        if (!reset && DUT.inst.read_en && !fifo_empty) begin
            $display(
                "TIME=%0t | READ | DATA=%h | EMPTY=%b",
                $time, DUT.inst.read_data, fifo_empty
            );
        end
    end

    // Monitor FIFO flags
    always @(posedge clkA) begin
        if (!reset)
            $display("TIME=%0t | FIFO_FULL=%b", $time, fifo_full);
    end

    always @(posedge clkB) begin
        if (!reset)
            $display("TIME=%0t | FIFO_EMPTY=%b", $time, fifo_empty);
    end

    // Main test sequence
    initial begin

        // Initial clock settings
        clkA = 0;
        clkB = 0;
        reset = 1;
        period_A = 10.0;
        period_B = 10.0;

        $display("\n==================================");
        $display("ASYNCHRONOUS FIFO TEST STARTED");
        $display("==================================");

        // TC1: 100 MHz / 100 MHz
        $display("\nTC1: CLK A=100 MHz, CLK B=100 MHz");

        apply_reset();
        #3000;

        $display("TC1 READ COUNT  = %0d", read_count);
        $display("TC1 ERROR COUNT = %0d", error_count);

        // TC2: 100 MHz / 75 MHz
        $display("\nTC2: CLK A=100 MHz, CLK B=75 MHz");

        set_clocks(10.0, 13.333);
        #3000;

        $display("TC2 READ COUNT  = %0d", read_count);
        $display("TC2 ERROR COUNT = %0d", error_count);

        // TC3: 75 MHz / 100 MHz
        $display("\nTC3: CLK A=75 MHz, CLK B=100 MHz");

        set_clocks(13.333, 10.0);
        #3000;

        $display("TC3 READ COUNT  = %0d", read_count);
        $display("TC3 ERROR COUNT = %0d", error_count);

        // TC4: FIFO FULL test
        $display("\nTC4: FIFO FULL TEST");

        set_clocks(5.0, 6.6665);

        // Disable controller read request
        force DUT.inst.read_en = 1'b0;

        wait_for_full();

        $display("FIFO_FULL = %b", fifo_full);

        // Resume reading
        release DUT.inst.read_en;

        #2000;

        $display("FIFO_FULL AFTER READING = %b", fifo_full);

        // TC5: FIFO EMPTY test
        $display("\nTC5: FIFO EMPTY TEST");

        // Reset to start a clean empty test
        release DUT.inst.read_en;
        apply_reset();

        // Stop writes so FIFO can drain
        force DUT.inst.write_en = 1'b0;

        wait_for_empty();

        $display("FIFO_EMPTY = %b", fifo_empty);

        release DUT.inst.write_en;

        $display("\n==================================");
        $display("ALL TEST CASES COMPLETED");
        $display("==================================");

        $display("FINAL READ COUNT  = %0d", read_count);
        $display("FINAL ERROR COUNT = %0d", error_count);

        $finish;
    end

endmodule
