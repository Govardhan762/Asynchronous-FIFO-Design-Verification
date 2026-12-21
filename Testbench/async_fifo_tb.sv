`timescale 1ns/1ps

module async_fifo_tb;

    // Parameters
    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 4;
    parameter FIFO_DEPTH = (1 << ADDR_WIDTH);

    // Write Interface
    logic wr_clk;
    logic wr_rst_n;
    logic wr_en;
    logic [DATA_WIDTH-1:0] wr_data;
    logic full;

    // Read Interface
    logic rd_clk;
    logic rd_rst_n;
    logic rd_en;
    logic [DATA_WIDTH-1:0] rd_data;
    logic empty;

    // Scoreboard
    logic [DATA_WIDTH-1:0] expected_queue[$];
    logic [DATA_WIDTH-1:0] expected_data;

    integer total_writes = 0;
    integer total_reads  = 0;
    integer total_errors = 0;

    // FIFO Instance
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .wr_en(wr_en),
        .wr_data(wr_data),
        .full(full),

        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .rd_en(rd_en),
        .rd_data(rd_data),
        .empty(empty)
    );

    // Write Clock: 10 ns
    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    // Read Clock: 14 ns
    initial begin
        rd_clk = 0;
        forever #7 rd_clk = ~rd_clk;
    end

    // --------------------------------
    // WRITE TASK
    // --------------------------------

    task automatic fifo_write(input logic [DATA_WIDTH-1:0] data);

        bit write_accepted;

        begin
            @(negedge wr_clk);

            wr_en = 1;
            wr_data = data;

            @(posedge wr_clk);

            write_accepted = !full;

            #1;

            if (write_accepted) begin

                expected_queue.push_back(data);

                total_writes++;

                $display("WRITE PASS: Data=%0h", data);

            end
            else begin

                $display("WRITE BLOCKED: FIFO FULL, Data=%0h", data);

            end

            @(negedge wr_clk);

            wr_en = 0;

        end

    endtask

    // --------------------------------
    // READ TASK WITH SCOREBOARD
    // --------------------------------

    task automatic fifo_read;

        begin

            @(negedge rd_clk);

            rd_en = 1;

            @(posedge rd_clk);

            if (empty === 1'b0) begin

                if (expected_queue.size() == 0)
                    $fatal(1, "SCOREBOARD ERROR: Queue is empty");

                expected_data = expected_queue[0];

                #1;

                if (rd_data !== expected_data) begin

                    total_errors++;

                    $display("--------------------------------");
                    $display("READ ERROR");
                    $display("Expected Data = %0h", expected_data);
                    $display("Actual Data   = %0h", rd_data);
                    $display("--------------------------------");

                    $fatal(1, "SCOREBOARD DATA MISMATCH");

                end
                else begin

                    $display("READ PASS: Expected=%0h Actual=%0h",
                             expected_data, rd_data);

                end

                expected_queue.pop_front();

                total_reads++;

            end
            else begin

                $display("READ BLOCKED: FIFO EMPTY");

            end

            @(negedge rd_clk);

            rd_en = 0;

        end

    endtask

    // --------------------------------
    // MAIN TEST SEQUENCE
    // --------------------------------

    integer i;

    initial begin

        wr_rst_n = 0;
        rd_rst_n = 0;

        wr_en = 0;
        rd_en = 0;

        wr_data = 0;

        expected_queue.delete();

        $display("\n====================================");
        $display(" ASYNCHRONOUS FIFO VERIFICATION");
        $display(" WITH SELF-CHECKING SCOREBOARD");
        $display("====================================");

        // TEST 1: RESET

        #30;

        wr_rst_n = 1;
        rd_rst_n = 1;

        repeat(3) @(posedge rd_clk);

        #1;

        if (empty !== 1 || full !== 0)
            $fatal(1, "RESET TEST FAILED");

        $display("\nRESET TEST PASSED");

        // TEST 2: WRITE OPERATION

        $display("\nTEST 2: FIFO WRITE");

        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin

            fifo_write(i + 1);

        end

        repeat(3) @(posedge wr_clk);

        #1;

        if (full !== 1)
            $fatal(1, "FULL FLAG TEST FAILED");

        $display("FIFO WRITE TEST PASSED");
        $display("FULL FLAG TEST PASSED");

        // TEST 3: OVERFLOW PROTECTION

        $display("\nTEST 3: OVERFLOW TEST");

        begin

            logic [ADDR_WIDTH:0] old_wr_ptr;

            old_wr_ptr = dut.wr_ptr_bin;

            fifo_write(8'hFF);

            if (dut.wr_ptr_bin !== old_wr_ptr)
                $fatal(1, "OVERFLOW PROTECTION FAILED");

        end

        $display("OVERFLOW TEST PASSED");

        // TEST 4: READ AND SCOREBOARD CHECK

        $display("\nTEST 4: FIFO READ WITH SCOREBOARD");

        for (i = 0; i < FIFO_DEPTH; i = i + 1) begin

            fifo_read();

        end

        repeat(3) @(posedge rd_clk);

        #1;

        if (empty !== 1)
            $fatal(1, "EMPTY FLAG TEST FAILED");

        if (expected_queue.size() != 0)
            $fatal(1, "SCOREBOARD QUEUE NOT EMPTY");

        $display("FIFO READ TEST PASSED");
        $display("EMPTY FLAG TEST PASSED");
        $display("SCOREBOARD TEST PASSED");

        // TEST 5: UNDERFLOW PROTECTION

        $display("\nTEST 5: UNDERFLOW TEST");

        begin

            logic [ADDR_WIDTH:0] old_rd_ptr;

            old_rd_ptr = dut.rd_ptr_bin;

            @(negedge rd_clk);

            rd_en = 1;

            @(posedge rd_clk);

            #1;

            if (dut.rd_ptr_bin !== old_rd_ptr)
                $fatal(1, "UNDERFLOW PROTECTION FAILED");

            @(negedge rd_clk);

            rd_en = 0;

        end

        $display("UNDERFLOW TEST PASSED");

        // FINAL SUMMARY

        $display("\n====================================");
        $display("       FINAL VERIFICATION REPORT");
        $display("====================================");

        $display("Total Successful Writes : %0d", total_writes);
        $display("Total Successful Reads  : %0d", total_reads);
        $display("Total Errors            : %0d", total_errors);
        $display("Remaining Queue Entries : %0d",
                 expected_queue.size());

        if (total_errors == 0 &&
            total_writes == FIFO_DEPTH &&
            total_reads == FIFO_DEPTH &&
            expected_queue.size() == 0) begin

            $display("\nALL FIFO TESTS PASSED");
            $display("SCOREBOARD VERIFICATION PASSED");

        end
        else begin

            $fatal(1, "FIFO VERIFICATION FAILED");

        end

        $display("====================================");

        #50;

        $finish;

    end

endmodule
