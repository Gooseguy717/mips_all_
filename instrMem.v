module instrMem (
    input wire clk,
    input wire rst,
    input wire [31:0] addr,
    output wire [31:0] data
);

    reg [31:0] rom [0:9];
    integer i;

    initial begin
        for (i = 0; i < 10; i = i + 1)
            rom[i] = 32'd0;

        rom[0] = 32'hA00000AA;
        rom[1] = 32'h10000011;
        rom[2] = 32'h20000022;
        rom[3] = 32'h30000033;
        rom[4] = 32'h40000044;
        rom[5] = 32'h50000055;
        rom[6] = 32'h60000066;
        rom[7] = 32'h70000077;
        rom[8] = 32'h80000088;
        rom[9] = 32'h90000099;
    end

    assign data = (!rst && addr < 40 && addr % 4 == 0)
              ? rom[addr / 4]
              : 32'd0;;

endmodule
