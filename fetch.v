module fetch (
    input wire clk,
    input wire rst,
    input wire ex_mem_pc_src,
    input wire [31:0] ex_mem_npc,
    output wire [31:0] if_id_instr,
    output wire [31:0] if_id_npc
);

    wire [31:0] pc_out;
    wire [31:0] pc_mux;
    wire [31:0] next_pc;
    wire [31:0] instr_data;

    mux m0 (
        .y(pc_mux),
        .a(next_pc),
        .b(ex_mem_npc),
        .sel(ex_mem_pc_src)
    );

    pc pc0 (
        .clk(clk),
        .rst(rst),
        .pc_in(pc_mux),
        .pc_out(pc_out)
    );

    incrementer inc0 (
        .clk(clk),
        .rst(rst),
        .pcin(pc_out),
        .pcout(next_pc)
    );

    instrMem imMem0 (
        .clk(clk),
        .rst(rst),
        .addr(pc_out),
        .data(instr_data)
    );

    ifIdLatch ifIdLatch0 (
        .clk(clk),
        .rst(rst),
        .pc_in(next_pc),
        .instr_in(instr_data),
        .pc_out(if_id_npc),
        .instr_out(if_id_instr)
    );

endmodule
