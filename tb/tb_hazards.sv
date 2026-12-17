`timescale 1ns / 1ps
// Stronger self-checking testbench for the 5-stage RV32I pipeline.
// Targets cases the original tb.sv does not exercise:
//   - non-idempotent instructions (catches duplicate fetch / wrong next-PC)
//   - WB -> ID hazard at distance 3 (register file needs write-through bypass)
//   - EX/MEM forwarding of LUI / AUIPC / JAL results (not the ALU result)
module tb_hazards;

logic clk = 0;
logic reset;
logic [31:0] write_data, pc, instruction, aluresult_out_memwb, dm_out_memwb;
logic [4:0]  rd_out_memwb;
int errors = 0;

top_module dut(
    .clk(clk), .reset(reset), .write_data(write_data), .pc(pc),
    .instruction(instruction), .aluresult_out_memwb(aluresult_out_memwb),
    .dm_out_memwb(dm_out_memwb), .rd_out_memwb(rd_out_memwb)
);

always #5 clk = ~clk;

initial begin
    for (int i = 0; i < 256; i++) dut.u2.instruction_memory[i] = 32'h00000013; // nop
    for (int i = 0; i < 32;  i++) dut.u6.register_file[i]      = 32'h0;

    dut.u2.instruction_memory[0]  = 32'h00100093; // addi x1, x0, 1
    dut.u2.instruction_memory[1]  = 32'h00108093; // addi x1, x1, 1     (EX/MEM fwd)   x1=2
    dut.u2.instruction_memory[2]  = 32'h00108093; // addi x1, x1, 1     (EX/MEM fwd)   x1=3
    dut.u2.instruction_memory[3]  = 32'h00700113; // addi x2, x0, 7
    dut.u2.instruction_memory[4]  = 32'h00000013; // nop
    dut.u2.instruction_memory[5]  = 32'h00000013; // nop
    dut.u2.instruction_memory[6]  = 32'h000101B3; // add  x3, x2, x0    (distance 3)   x3=7
    dut.u2.instruction_memory[7]  = 32'h12308237; // lui  x4, 0x12308   (rs1 field = x1, nonzero)
    dut.u2.instruction_memory[8]  = 32'h67820213; // addi x4, x4, 0x678 (fwd from LUI) x4=0x12308678
    dut.u2.instruction_memory[9]  = 32'h00000297; // auipc x5, 0        x5=36
    dut.u2.instruction_memory[10] = 32'h00428293; // addi x5, x5, 4     (fwd from AUIPC) x5=40
    dut.u2.instruction_memory[11] = 32'h0080036F; // jal  x6, +8        x6=48, -> idx13
    dut.u2.instruction_memory[12] = 32'h00100393; // addi x7, x0, 1     must be flushed
    dut.u2.instruction_memory[13] = 32'h00030413; // addi x8, x6, 0     x8=48
    dut.u2.instruction_memory[14] = 32'h00100F93; // addi x31, x0, 1    end marker
    dut.u2.instruction_memory[15] = 32'h0000006F; // jal  x0, 0         spin
end

initial begin
    reset = 1;
    repeat (2) @(posedge clk);
    reset = 0;
end

task automatic check(string name, logic [31:0] actual, logic [31:0] expected, string why); 
    if (actual !== expected) begin
        errors++;
        $display("FAIL: %-4s = 0x%08h (expected 0x%08h)  <- %s", name, actual, expected, why);
    end else
        $display("PASS: %-4s = 0x%08h", name, actual);
endtask

initial begin
    wait (reset == 0);
    wait (rd_out_memwb == 5'd31);
    @(posedge clk); #1;
    $display("\n===== HAZARD / FORWARDING CHECK =====");
    check("x1", dut.u6.register_file[1], 32'd3,         "instructions executed more than once (next-PC bug)");
    check("x2", dut.u6.register_file[2], 32'd7,         "basic addi");
    check("x3", dut.u6.register_file[3], 32'd7,         "WB->ID distance-3 hazard: register file needs write-through");
    check("x4", dut.u6.register_file[4], 32'h12308678,  "EX/MEM forwarding sends ALU result instead of LUI imm");
    check("x5", dut.u6.register_file[5], 32'd40,        "EX/MEM forwarding sends ALU result instead of AUIPC pc+imm");
    check("x6", dut.u6.register_file[6], 32'd48,        "JAL return address");
    check("x7", dut.u6.register_file[7], 32'd0,         "JAL flush");
    check("x8", dut.u6.register_file[8], 32'd48,        "JAL result read 3 cycles later (write-through)");
    if (errors == 0) $display("\n*** ALL TESTS PASSED ***\n");
    else             $display("\n*** %0d TEST(S) FAILED ***\n", errors);
    $finish;
end

initial begin
    #3000;
    $display("TIMEOUT: end marker (x31) never reached writeback");
    $finish;
end

endmodule
