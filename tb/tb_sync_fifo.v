`timescale 1ns/1ps

module tb_sync_fifo;

    parameter DATA_WIDTH = 8;
    parameter DEPTH = 16;

    reg clk;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full;
    wire empty;
    wire [$clog2(DEPTH):0] count;

    integer i;
    integer errors;

    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty),
        .count(count)
    );

    always #5 clk = ~clk;

    task write_data(input [7:0] data);
        begin
            @(negedge clk);
            wr_en = 1;
            data_in = data;
            @(negedge clk);
            wr_en = 0;
        end
    endtask

    task read_data(input [7:0] expected);
        begin
            @(negedge clk);
            rd_en = 1;
            @(posedge clk);
            #1;
            if (data_out !== expected) begin
                $display("ERROR: Expected %h, Got %h", expected, data_out);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Read %h", data_out);
            end
            @(negedge clk);
            rd_en = 0;
        end
    endtask

    initial begin
        $dumpfile("fifo_waveform.vcd");
        $dumpvars(0, tb_sync_fifo);

        clk = 0;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;
        errors = 0;

        $display("================================");
        $display("SYNCHRONOUS FIFO VERIFICATION");
        $display("================================");

        // Reset
        repeat(2) @(negedge clk);
        rst = 0;
        #1;

        if (empty && count == 0)
            $display("PASS: FIFO reset");
        else begin
            $display("ERROR: Reset failed");
            errors = errors + 1;
        end

        // Test 1: Normal write and read
        $display("\nTest 1: Normal write and read");

        write_data(8'hA1);
        write_data(8'hB2);
        write_data(8'hC3);

        read_data(8'hA1);
        read_data(8'hB2);
        read_data(8'hC3);

        if (empty)
            $display("PASS: FIFO empty after reading all data");
        else
            errors = errors + 1;

        // Test 2: Full condition
        $display("\nTest 2: FIFO full condition");

        for (i = 0; i < DEPTH; i = i + 1)
            write_data(i);

        if (full && count == DEPTH)
            $display("PASS: FIFO full");
        else begin
            $display("ERROR: Full condition failed");
            errors = errors + 1;
        end

        // Attempt write when full
        write_data(8'hFF);

        if (full && count == DEPTH)
            $display("PASS: Write blocked when full");
        else
            errors = errors + 1;

        // Test 3: Read all entries
        $display("\nTest 3: Read all FIFO entries");

        for (i = 0; i < DEPTH; i = i + 1)
            read_data(i);

        if (empty && count == 0)
            $display("PASS: FIFO empty after complete read");
        else
            errors = errors + 1;

        // Test 4: Read when empty
        $display("\nTest 4: Read blocked when empty");

        @(negedge clk);
        rd_en = 1;

        @(posedge clk);
        #1;

        if (empty && count == 0 && data_out == 8'h0F)
            $display("PASS: Read blocked when empty, output holds previous data");
        else begin
            $display("ERROR: Empty FIFO read protection failed");
            errors = errors + 1;
        end

        @(negedge clk);
        rd_en = 0;

        // Test 5: Pointer wraparound
        $display("\nTest 5: Pointer wraparound");

        for (i = 0; i < DEPTH; i = i + 1)
            write_data(i + 8'h20);

        for (i = 0; i < DEPTH; i = i + 1)
            read_data(i + 8'h20);

        if (empty)
            $display("PASS: Pointer wraparound");
        else
            errors = errors + 1;

        // Test 6: Simultaneous read and write
        $display("\nTest 6: Simultaneous read and write");

        write_data(8'h11);
        write_data(8'h22);

        @(negedge clk);
        wr_en = 1;
        rd_en = 1;
        data_in = 8'h33;

        @(posedge clk);
        #1;

        if (data_out !== 8'h11) begin
            $display("ERROR: Simultaneous read data mismatch");
            errors = errors + 1;
        end
        else
            $display("PASS: Simultaneous read returned 11");

        @(negedge clk);
        wr_en = 0;
        rd_en = 0;

        read_data(8'h22);
        read_data(8'h33);

        if (empty && count == 0)
            $display("PASS: Simultaneous operation occupancy");
        else
            errors = errors + 1;

        // Final result
        $display("\n================================");

        if (errors == 0)
            $display("ALL FIFO TESTS PASSED");
        else
            $display("FIFO TESTS FAILED: %0d errors", errors);

        $display("================================");

        $finish;
    end

endmodule
