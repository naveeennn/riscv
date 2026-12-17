`timescale 1ns / 1ps
module MEM_WBreg(
input clk,
input reset,
input regwrite_in,
input [2:0] wb_mux_in,
input memtoreg_in,
input [31:0] alu_result_in,
input [31:0] data_mem_in,
input [31:0] pc_fourin,
input [4:0]  rd_in,
input [31:0] imm_in,
input [31:0] address_in,
output logic regwrite_out,
output logic [2:0] wb_mux_out,
output logic memtoreg_out,
output logic [31:0] alu_result_out,
output logic [31:0] pc_fourout,
output logic [31:0] data_mem_out,
output logic [4:0]  rd_out,
output logic [31:0] imm_out,
output logic [31:0] address_out
);

always_ff@(posedge clk)
begin
if(reset)
begin
alu_result_out   <= 0;
pc_fourout       <= 0;
data_mem_out     <= 0;
rd_out           <= 0;
regwrite_out     <= 0;
memtoreg_out     <= 0;
wb_mux_out       <= 0;
imm_out          <= 0;
address_out      <= 0;
end
else
begin
alu_result_out   <= alu_result_in;
pc_fourout       <= pc_fourin;
data_mem_out     <= data_mem_in;
rd_out           <= rd_in;
regwrite_out     <= regwrite_in;
memtoreg_out     <= memtoreg_in;
wb_mux_out       <= wb_mux_in;
imm_out          <= imm_in;
address_out      <= address_in;
end
end
endmodule

