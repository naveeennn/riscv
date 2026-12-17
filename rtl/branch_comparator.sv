`timescale 1ns / 1ps
module branch_com(
input  [31:0] reg1,
input  [31:0] reg2,
input branch,
input [2:0] type1,
output logic branch_taken
    );
    
 localparam logic [2:0] BEQ  = 3'b000;
 localparam logic [2:0] BNE  = 3'b001;
 localparam logic [2:0] BGE  = 3'b101;
 localparam logic [2:0] BLT  = 3'b100;
 localparam logic [2:0] BGEU = 3'b111;
 localparam logic [2:0] BLTU = 3'b110;

always_comb
begin
if(branch)
begin
branch_taken = 0;
case(type1)
BEQ:begin
if(reg1 == reg2)
branch_taken = 1;
end
BNE:begin
if(reg1 != reg2)
branch_taken = 1;
end
BGE:begin
if($signed(reg1) >= $signed(reg2))
branch_taken = 1;
end
BLT:begin
if($signed(reg1) < $signed(reg2))
branch_taken = 1;
end
BGEU:begin
if(reg1 >= reg2)
branch_taken = 1;
end
BLTU:begin
if(reg1 < reg2)
branch_taken = 1;
end
default:branch_taken = 0;
endcase
end  
else
branch_taken = 0;   
end
endmodule

