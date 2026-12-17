`timescale 1ns / 1ps 
module forwarding_unit(
input regwrite_exmem,
input regwrite_memwb,
input [4:0] rd_exmem,
input [4:0] rd_memwb,
input [4:0] rs1_idex,
input [4:0] rs2_idex,
output logic [1:0] forward_A,
output logic [1:0] forward_B
);


localparam logic [1:0] ID_EX = 2'b00;
localparam logic [1:0] EX_MEM = 2'b01;
localparam logic [1:0] MEM_WB = 2'b10;

always_comb
begin
forward_A = ID_EX;
if(regwrite_exmem == 1 && rd_exmem != 5'b00000 && rd_exmem == rs1_idex)
forward_A = EX_MEM;
else if(regwrite_memwb == 1 && rd_memwb != 5'b00000 && rd_memwb == rs1_idex)
forward_A = MEM_WB;
else
forward_A = ID_EX;
end

always_comb
begin
forward_B = ID_EX;
if(regwrite_exmem == 1 && rd_exmem != 5'b00000 && rd_exmem == rs2_idex)
forward_B = EX_MEM;
else if(regwrite_memwb == 1 && rd_memwb != 5'b00000 && rd_memwb == rs2_idex)
forward_B = MEM_WB;
else
forward_B = ID_EX;
end 
endmodule
