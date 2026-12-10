
`timescale 1ns / 1ps

module tb_fetch;

    reg clk = 0;
    reg rst = 1;
    reg ex_mem_pc_src = 0;
    reg [31:0] ex_mem_npc = 0;

    wire [31:0] if_id_instr;
    wire [31:0] if_id_npc;

    integer errors = 0;

    fetch dut (
        .clk(clk),
        .rst(rst),
        .ex_mem_pc_src(ex_mem_pc_src),
        .ex_mem_npc(ex_mem_npc),
        .if_id_instr(if_id_instr),
        .if_id_npc(if_id_npc)
    );

    always #5 clk = ~clk;

    initial begin
        #2 rst = 0;

        // Test normal instruction fetching
        @(posedge clk);
        #1;
        if (if_id_instr !== 32'hA00000AA || if_id_npc !== 1)
            errors = errors + 1;

        @(posedge clk);
        #1;
        if (if_id_instr !== 0 || if_id_npc !== 2)
            errors = errors + 1;

        @(posedge clk);
        #1;
        if (if_id_instr !== 0 || if_id_npc !== 3)
            errors = errors + 1;

        @(posedge clk);
        #1;
        if (if_id_instr !== 0 || if_id_npc !== 4)
            errors = errors + 1;

        @(posedge clk);
        #1;
        if (if_id_instr !== 32'h10000011 || if_id_npc !== 5)
            errors = errors + 1;

        // Test branch selection
        @(negedge clk);
        ex_mem_pc_src = 1;
        ex_mem_npc = 8;

        @(posedge clk);
        #1;
        if (if_id_instr !== 0 || if_id_npc !== 6)
            errors = errors + 1;

        @(negedge clk);
        ex_mem_pc_src = 0;

        @(posedge clk);
        #1;
        if (if_id_instr !== 32'h20000022 || if_id_npc !== 9)
            errors = errors + 1;

        // Test reset
        @(negedge clk);
        rst = 1;

        #1;
        if (if_id_instr !== 0 || if_id_npc !== 0 ||
            dut.pc_out !== 0)
            errors = errors + 1;

        @(negedge clk);
        rst = 0;

        @(posedge clk);
        #1;
        if (if_id_instr !== 32'hA00000AA || if_id_npc !== 1)
            errors = errors + 1;

        // Display results
        if (errors == 0)
            $display("ALL FETCH TESTS PASSED");
        else
            $display("FETCH TESTS FAILED: %0d", errors);

        $finish;
    end

endmodule
