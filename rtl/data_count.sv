`timescale 1ns / 1ps
module data_count(
input clk,
input [7:0]address,
input read_enable,
input write_enable,
input [31:0] write_data,
output logic [31:0] read_data
    );

logic [31:0] memory [0:255]; 

always_ff @(posedge clk)

begin
if(write_enable)
memory[address] <= write_data;
end

always_comb

begin
read_data = 0;
if(read_enable)
read_data = memory[address];
end  
 
endmodule

