`timescale 1ns / 1ps
module instruct_mem(
input  [31:0] pc,
output logic [31:0] instruction
 );
 
 logic [31:0] instruction_memory [31:0];
 
 always_comb
 begin
 instruction = instruction_memory[pc[6:2]];
 end
 
 endmodule
