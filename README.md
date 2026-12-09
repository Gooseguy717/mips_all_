# MIPS Five-Stage Pipeline (Vivado)

Files:
- `mips_pipeline.v` — complete standalone datapath and four pipeline latches
- `mips_pipeline_tb.v` — Vivado simulation testbench
- `instr.mem` — supplied 24 instructions
- `data.mem` — six supplied memory words (0, 1, 2, 3, 4, 5)

## Vivado setup
1. Create an RTL project and add `mips_pipeline.v` as a design source.
2. Add `mips_pipeline_tb.v`, `instr.mem`, and `data.mem` as simulation sources.
3. Set `mips_pipeline_tb` as simulation top; run Behavioral Simulation.
4. If `$readmemb` cannot find files, ensure the .mem files are in the simulator working directory and check the simulation log.
5. Add `uut.pc`, `uut.ifid_instruction`, `uut.idex_a`, `uut.idex_b`, `uut.alu_result`, `uut.exmem_alu`, `uut.memwb_read_data`, `uut.wb_value`, `uut.regfile[1]`, `uut.regfile[2]`, `uut.regfile[3]` to the waveform. Set numeric radix to decimal for register values.
6. Capture timing diagram screenshots plus the PASS message. Submit the RTL, testbench, .mem files, README and screenshots.

## Expected results
- LW $1, 1($0) loads 1 into $1.
- LW $2, 2($0) loads 2 into $2.
- LW $3, 3($0) loads 3 into $3.
- ADD $1, $1, $2 -> $1 = 3.
- ADD $1, $1, $3 -> $1 = 6.
- ADD $1, $1, $1 -> $1 = 12.
- **Additional instruction in supplied screenshot:** ADD $1, $1, $0 -> $1 remains 12.

**Architecture notes**
- Instruction addresses are byte addresses: `PC` increases by 4; instruction ROM uses `PC[9:2]`.
- Data memory in this lab is **word-indexed** (0, 1, 2...) so the provided LW immediate values 1/2/3 load the second/third/fourth words. Conventional byte-addressed MIPS would need aligned offsets 4/8/12 and an address shift.
- `1000_0000_...` padding words have an unsupported opcode in this subset; they intentionally have no side effects (like bubbles) but are **not** standard MIPS NOP encoding (which is 0x00000000).
- No forwarding or automatic load-use hazard stalls; the provided program has enough padding for its dependencies.
- Branches are resolved in MEM and squash three younger instructions on a taken BEQ.
- This is a standalone complete design. When integrating pre-existing stage modules from a class project, match their exact port names and interfaces rather than assuming a drop-in substitution.
