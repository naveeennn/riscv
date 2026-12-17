`timescale 1ns / 1ps
module alu_control(
input [6:0] funct7,
input [2:0] funct3,
input [1:0] aluop,
output logic [3:0] op
    );

localparam logic [1:0] force_add   = 2'b00;
localparam logic [1:0] branch_comp = 2'b01;
localparam logic [1:0] R_type      = 2'b10;
localparam logic [1:0] I_type      = 2'b11;

always_comb
begin
op = 4'b0000;

unique case(aluop)
force_add:   op = 4'b0000;
branch_comp: op = 4'b0000;
R_type:begin
case(funct3)
3'b000:begin
if(funct7 == 7'b0000000)
op = 4'b0000;
else if(funct7 == 7'b0100000)
op = 4'b0001;
end
3'b111: begin
if(funct7 == 7'b0000000)
op = 4'b0010;
end
3'b110: begin
if(funct7 == 7'b0000000)
op = 4'b0011;
end
3'b100: begin
if(funct7 == 7'b0000000)
op = 4'b0100;
end
3'b001: begin
if(funct7 == 7'b0000000)
op = 4'b0101;
end
3'b101: begin
if(funct7 == 7'b0000000)
op = 4'b0110;
else if(funct7 == 7'b0100000)
op = 4'b0111;
end
3'b010: begin
if(funct7 == 7'b0000000)
op = 4'b1000;
end
3'b011: begin
if(funct7 == 7'b0000000)
op = 4'b1001;
end
endcase
end
I_type:begin
case(funct3)
3'b000:op = 4'b0000;
3'b111:op = 4'b0010;
3'b110:op = 4'b0011;
3'b100:op = 4'b0100;
3'b001: begin
if(funct7 == 7'b0000000)
op = 4'b0101;
end
3'b101: begin
if(funct7 == 7'b0000000)
op = 4'b0110;
else if(funct7 == 7'b0100000)
op = 4'b0111;
end
3'b010:op = 4'b1000;
3'b011:op = 4'b1001;
endcase
end
endcase
end  
endmodule

