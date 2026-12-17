`timescale 1ns / 1ps
module im_gen(
input reset,
input [2:0] type1,
input [31:0] instruction,
output logic [31:0] imm
    );

localparam logic [2:0] R = 3'b000;
localparam logic [2:0] I = 3'b001;
localparam logic [2:0] S = 3'b010;
localparam logic [2:0] B = 3'b011;
localparam logic [2:0] J = 3'b101;
localparam logic [2:0] U = 3'b110;

always_comb
begin
if(reset)
imm = 32'b0;
else
begin
case(type1)
R:imm = 32'b0;
I:begin
if(instruction[31])
begin
imm[31:12] = {20{1'b1}};
imm[11:0]  = instruction[31:20];
end
else
begin
imm[31:12] = 20'b0;
imm[11:0]  = instruction[31:20];
end
end
S:begin
if(instruction[31])
begin
imm[31:12] = {20{1'b1}};
imm[11:5]  = instruction[31:25];
imm[4:0]   = instruction[11:7];
end
else
begin
imm[31:12] = 20'b0;
imm[11:5]  = instruction[31:25];
imm[4:0]   = instruction[11:7];
end
end
B:begin
if(instruction[31])
begin
imm[31:13] = {19{1'b1}};
imm[12]    = instruction[31];
imm[10:5]  = instruction[30:25];
imm[4:1]   = instruction[11:8];
imm[11]    = instruction[7];
imm[0]     = 0;
end
else
begin
imm[31:13] = 19'b0;
imm[12]    = instruction[31];
imm[10:5]  = instruction[30:25];
imm[4:1]   = instruction[11:8];
imm[11]    = instruction[7];
imm[0]     = 0;
end
end
J:begin
if(instruction[31])
begin
imm[31:21] = {11{1'b1}};
imm[20]    = instruction[31];
imm[10:1]  = instruction[30:21];
imm[19:12] = instruction[19:12];
imm[11]    = instruction[20];
imm[0]     = 0; 
end
else
begin
imm[31:21] = 11'b0;
imm[20]    = instruction[31];
imm[10:1]  = instruction[30:21];
imm[19:12] = instruction[19:12];
imm[11]    = instruction[20];
imm[0]     = 0;
end
end
U: imm[31:0] = {instruction[31:12],12'b0};
default:imm = 32'b0;
endcase
end
end 
endmodule

