module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    // Write interface
    input  logic                  wr_clk,
    input  logic                  wr_rst_n,
    input  logic                  wr_en,
    input  logic [DATA_WIDTH-1:0] wr_data,
    output logic                  full,

    // Read interface
    input  logic                  rd_clk,
    input  logic                  rd_rst_n,
    input  logic                  rd_en,
    output logic [DATA_WIDTH-1:0] rd_data,
    output logic                  empty
);
// FIFO Memory
logic [DATA_WIDTH-1:0] mem [0:(1<<ADDR_WIDTH)-1];
// Write Pointer
logic [ADDR_WIDTH:0] wr_ptr_bin;
logic [ADDR_WIDTH:0] wr_ptr_gray;
// Read Pointer
logic [ADDR_WIDTH:0] rd_ptr_bin;
logic [ADDR_WIDTH:0] rd_ptr_gray;
// Synchronization of write pointer into read clock domain
logic [ADDR_WIDTH:0] wr_ptr_gray_sync1;
logic [ADDR_WIDTH:0] wr_ptr_gray_sync2;

// Synchronization of read pointer into write clock domain
logic [ADDR_WIDTH:0] rd_ptr_gray_sync1;
logic [ADDR_WIDTH:0] rd_ptr_gray_sync2;
// Write pointer synchronization
always_ff @(posedge rd_clk or negedge rd_rst_n) begin
    if (!rd_rst_n) begin
        wr_ptr_gray_sync1 <= '0;
        wr_ptr_gray_sync2 <= '0;
    end
    else begin
        wr_ptr_gray_sync1 <= wr_ptr_gray;
        wr_ptr_gray_sync2 <= wr_ptr_gray_sync1;
    end
end
// Read pointer synchronization
always_ff @(posedge wr_clk or negedge wr_rst_n) begin
    if (!wr_rst_n) begin
        rd_ptr_gray_sync1 <= '0;
        rd_ptr_gray_sync2 <= '0;
    end
    else begin
        rd_ptr_gray_sync1 <= rd_ptr_gray;
        rd_ptr_gray_sync2 <= rd_ptr_gray_sync1;
    end
end
// Binary to Gray conversion
function automatic [ADDR_WIDTH:0] bin_to_gray(
    input logic [ADDR_WIDTH:0] bin
);
    begin
        bin_to_gray = (bin >> 1) ^ bin;
    end
endfunction
// Gray to Binary conversion
function automatic [ADDR_WIDTH:0] gray_to_bin(
    input logic [ADDR_WIDTH:0] gray
);

    integer i;

    begin
        gray_to_bin[ADDR_WIDTH] = gray[ADDR_WIDTH];

        for (i = ADDR_WIDTH-1; i >= 0; i = i-1) begin
            gray_to_bin[i] =
                gray_to_bin[i+1] ^ gray[i];
        end

    end

endfunction
// Write pointer logic
always_ff @(posedge wr_clk or negedge wr_rst_n) begin

    if (!wr_rst_n) begin
        wr_ptr_bin  <= '0;
        wr_ptr_gray <= '0;
    end

    else if (wr_en && !full) begin

        mem[wr_ptr_bin[ADDR_WIDTH-1:0]] <= wr_data;

        wr_ptr_bin <= wr_ptr_bin + 1'b1;

        wr_ptr_gray <= bin_to_gray(wr_ptr_bin + 1'b1);

    end

end
// Read pointer logic
always_ff @(posedge rd_clk or negedge rd_rst_n) begin

    if (!rd_rst_n) begin
        rd_ptr_bin  <= '0;
        rd_ptr_gray <= '0;
        rd_data     <= '0;
    end

    else if (rd_en && !empty) begin

        rd_data <= mem[rd_ptr_bin[ADDR_WIDTH-1:0]];

        rd_ptr_bin <= rd_ptr_bin + 1'b1;

        rd_ptr_gray <= bin_to_gray(rd_ptr_bin + 1'b1);

    end

end
// Next write pointer
logic [ADDR_WIDTH:0] wr_ptr_bin_next;
logic [ADDR_WIDTH:0] wr_ptr_gray_next;

// Full and empty detection
assign wr_ptr_bin_next  = wr_ptr_bin + (wr_en && !full);
assign wr_ptr_gray_next = bin_to_gray(wr_ptr_bin_next);

assign empty = (rd_ptr_gray == wr_ptr_gray_sync2);

assign full =
    (wr_ptr_gray_next ==
    {~rd_ptr_gray_sync2[ADDR_WIDTH:ADDR_WIDTH-1],
      rd_ptr_gray_sync2[ADDR_WIDTH-2:0]});

endmodule
