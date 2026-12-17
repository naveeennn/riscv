`timescale 1ns / 1ps
module EX_MEMreg(
input clk,
input reset,
input regwrite_in,
input [2:0] wb_mux_in,
input  memread_in,
input  memwrite_in,
input  memtoreg_in,
input [4:0] rd_in,
input [31:0] read_data2in,
input [31:0] pc_fourin,
input [31:0] aluresult_in,
input [31:0] imm_in,
input [31:0] address_in,
output logic regwrite_out,
output logic [2:0] wb_mux_out,
output logic memread_out,
output logic memwrite_out,
output logic memtoreg_out,
output logic [4:0] rd_out,
output logic [31:0] read_data2out,
output logic [31:0] pc_fourout,
output logic [31:0] aluresult_out,
output logic [31:0] imm_out,
output logic [31:0] address_out
);

always_ff@(posedge clk) 
begin
if(reset)
begin
memread_out  <= 0;
memwrite_out <= 0;
rd_out       <= 0;
memtoreg_out <= 0;
aluresult_out<= 0;
pc_fourout   <= 0;
read_data2out<= 0;
regwrite_out <= 0;
wb_mux_out   <= 0;
imm_out      <= 0;
address_out  <= 0;
end
else
begin
memread_out  <= memread_in;
memwrite_out <= memwrite_in;
rd_out       <= rd_in;
memtoreg_out <= memtoreg_in;
aluresult_out<= aluresult_in;
pc_fourout   <= pc_fourin;
read_data2out<= read_data2in;
regwrite_out <= regwrite_in; 
wb_mux_out   <= wb_mux_in;
imm_out      <= imm_in;
address_out  <= address_in;
end
end  
endmodule
 
