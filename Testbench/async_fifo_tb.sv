`timescale 1ns/1ps

module async_fifo_tb;

    logic wr_clk, rd_clk;
    logic wr_rst_n, rd_rst_n;

    logic wr_en, rd_en;
    logic [7:0] wr_data;
    logic [7:0] rd_data;

    logic full, empty;

    // Instantiate FIFO
    async_fifo #(
        .DATA_WIDTH(8),
        .ADDR_WIDTH(4)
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

    // Write clock: 10 ns
    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    // Read clock: 14 ns
    initial begin
        rd_clk = 0;
        forever #7 rd_clk = ~rd_clk;
    end

    // Test sequence
    initial begin

        wr_rst_n = 0;
        rd_rst_n = 0;

        wr_en = 0;
        rd_en = 0;
        wr_data = 0;

        #30;

        wr_rst_n = 1;
        rd_rst_n = 1;

        #20;

        $display("FIFO RESET COMPLETED");

        // Write data 25
        @(negedge wr_clk);
        wr_data = 8'd25;
        wr_en = 1;

        @(negedge wr_clk);
        wr_en = 0;

        $display("DATA WRITTEN: 25");

        // Wait for synchronization
        wait(empty == 0);

        // Read data
        @(negedge rd_clk);
        rd_en = 1;

        @(posedge rd_clk);
        #1;

        if (rd_data == 8'd25)
            $display("PASS: DATA READ = %0d", rd_data);
        else
            $display("FAIL: DATA MISMATCH");

        @(negedge rd_clk);
        rd_en = 0;

        #30;

        $finish;

    end

endmodule
