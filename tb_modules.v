
`timescale 1ns / 1ps

module tb_modules;

    reg clk = 0;
    reg rst = 1;
    reg sel = 0;

    reg [31:0] a = 0, b = 0;
    reg [31:0] pc_in = 0, addr = 0;
    reg [31:0] latch_pc = 0, latch_instr = 0;

    wire [31:0] mux_y, pc_out, inc_out;
    wire [31:0] rom_data;
    wire [31:0] latch_pc_out, latch_instr_out;

    integer errors = 0;

    always #5 clk = ~clk;

    mux u_mux (
        .a(a),
        .b(b),
        .sel(sel),
        .y(mux_y)
    );

    pc u_pc (
        .clk(clk),
        .rst(rst),
        .pc_in(pc_in),
        .pc_out(pc_out)
    );

    incrementer u_inc (
        .clk(clk),
        .rst(rst),
        .pcin(a),
        .pcout(inc_out)
    );

    instrMem u_rom (
        .clk(clk),
        .rst(rst),
        .addr(addr),
        .data(rom_data)
    );

    ifIdLatch u_latch (
        .clk(clk),
        .rst(rst),
        .pc_in(latch_pc),
        .instr_in(latch_instr),
        .pc_out(latch_pc_out),
        .instr_out(latch_instr_out)
    );

    initial begin
        #2 rst = 0;

        // Test MUX, incrementer, and ROM
        a = 12;
        b = 88;
        addr = 0;
        #1;

        if (mux_y !== 12 || inc_out !== 13 ||
            rom_data !== 32'hA00000AA)
            errors = errors + 1;

        // Test MUX and ROM
        sel = 1;
        addr = 4;
        #1;

        if (mux_y !== 88 || rom_data !== 32'h10000011)
            errors = errors + 1;

        // Test ROM addresses
        addr = 8;
        #1;
        if (rom_data !== 32'h20000022)
            errors = errors + 1;

        addr = 36;
        #1;
        if (rom_data !== 32'h90000099)
            errors = errors + 1;

        addr = 5;
        #1;
        if (rom_data !== 0)
            errors = errors + 1;

        // Test PC and IF/ID latch
        @(negedge clk);
        pc_in = 24;
        latch_pc = 25;
        latch_instr = 32'd10;

        @(posedge clk);
        #1;

        if (pc_out !== 24 || latch_pc_out !== 25 ||
            latch_instr_out !== 10)
            errors = errors + 1;

        // Test reset
        @(negedge clk);
        rst = 1;
        #1;

        if (pc_out !== 0 || latch_pc_out !== 0 ||
            latch_instr_out !== 0)
            errors = errors + 1;

        // Display results
        if (errors == 0)
            $display("ALL MODULE TESTS PASSED");
        else
            $display("MODULE TESTS FAILED: %0d", errors);

        $finish;
    end

endmodule
