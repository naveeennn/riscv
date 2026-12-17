`timescale 1ns / 1ps
module tb_basic;

logic clk;
logic reset;
logic [31:0] write_data;
logic [31:0] pc;
logic [31:0] instruction;
logic [31:0] aluresult_out_memwb;
logic [31:0] dm_out_memwb;
logic [4:0]  rd_out_memwb;

int errors = 0;

top_module dut(
    .clk(clk),
    .reset(reset),
    .write_data(write_data),
    .pc(pc),
    .instruction(instruction),
    .aluresult_out_memwb(aluresult_out_memwb),
    .dm_out_memwb(dm_out_memwb),
    .rd_out_memwb(rd_out_memwb)
);

// clock
always #5 clk = ~clk;

// -----------------------------------------------------------------
// Test program (hand-assembled RV32I). Word-addressed, PC/4 = index.
// Exercises: back-to-back ALU forwarding (EX/MEM + MEM/WB), a
// load-use hazard (stall + forward), a taken branch (flush),
// a jal (flush), jalr, lui, auipc.
// -----------------------------------------------------------------
initial begin
    dut.u2.instruction_memory[0]  = 32'h00500093; // addi x1,  x0, 5
    dut.u2.instruction_memory[1]  = 32'h00A00113; // addi x2,  x0, 10
    dut.u2.instruction_memory[2]  = 32'h002081B3; // add  x3,  x1, x2      -> 15
    dut.u2.instruction_memory[3]  = 32'h00302023; // sw   x3,  0(x0)
    dut.u2.instruction_memory[4]  = 32'h00002203; // lw   x4,  0(x0)       -> 15
    dut.u2.instruction_memory[5]  = 32'h001202B3; // add  x5,  x4, x1      -> load-use hazard, 20
    dut.u2.instruction_memory[6]  = 32'h00528463; // beq  x5,  x5, +8      -> taken, skip idx7
    dut.u2.instruction_memory[7]  = 32'h06300313; // addi x6,  x0, 99      -> must be flushed
    dut.u2.instruction_memory[8]  = 32'h00700393; // addi x7,  x0, 7       -> branch target
    dut.u2.instruction_memory[9]  = 32'h0080046F; // jal  x8,  +8          -> skip idx10
    dut.u2.instruction_memory[10] = 32'h03700493; // addi x9,  x0, 55      -> must be flushed
    dut.u2.instruction_memory[11] = 32'h12345537; // lui  x10, 0x12345
    dut.u2.instruction_memory[12] = 32'h00001597; // auipc x11,0x1
    dut.u2.instruction_memory[13] = 32'h00000667; // jalr x12, x0, 0       -> return addr, then loops to pc=0

    for (int i = 0; i < 32; i++)
        dut.u6.register_file[i] = 32'h0;
end

// reset
initial begin
    clk   = 0;
    reset = 1;
    repeat(2) @(posedge clk);
    reset = 0;
end

task automatic check(string name, logic [31:0] actual, logic [31:0] expected);
    if (actual !== expected) begin
        errors++;
        $display("FAIL: %-6s = 0x%08h (expected 0x%08h)", name, actual, expected);
    end else begin
        $display("PASS: %-6s = 0x%08h", name, actual);
    end
endtask

// Wait for the jalr (rd=x12) to retire to WB, then check architectural state
initial begin
    wait(reset == 0);
    wait(rd_out_memwb == 5'd12);
    @(posedge clk);  // let the register-file write complete
    #1;

    $display("\n===== REGISTER FILE CHECK =====");
    check("x1",  dut.u6.register_file[1],  32'd5);
    check("x2",  dut.u6.register_file[2],  32'd10);
    check("x3",  dut.u6.register_file[3],  32'd15);
    check("x4",  dut.u6.register_file[4],  32'd15);
    check("x5",  dut.u6.register_file[5],  32'd20);
    check("x6",  dut.u6.register_file[6],  32'd0);       // proves branch flush worked
    check("x7",  dut.u6.register_file[7],  32'd7);
    check("x8",  dut.u6.register_file[8],  32'd40);      // jal return addr (0x28)
    check("x9",  dut.u6.register_file[9],  32'd0);       // proves jal flush worked
    check("x10", dut.u6.register_file[10], 32'h12345000);
    check("x11", dut.u6.register_file[11], 32'h00001030);
    check("x12", dut.u6.register_file[12], 32'd56);      // jalr return addr (0x38)

    $display("\n===== DATA MEMORY CHECK =====");
    check("mem0", dut.u8.memory[0], 32'd15);

    if (errors == 0)
        $display("\n*** ALL TESTS PASSED ***\n");
    else
        $display("\n*** %0d TEST(S) FAILED ***\n", errors);

    $finish;
end

// safety timeout
initial begin
    #2000;
    $display("TIMEOUT: simulation did not complete");
    $finish;
end

endmodule