`timescale 1ns / 1ps
module alu(
input [31:0] a,
input [31:0] b,
input [3:0] op,
output logic [31:0] out,
output logic carry,
output logic zero,
output logic overflow,
output logic negative
);
logic [32:0] w1;
always_comb
begin
carry = 0;
zero = 0;
overflow = 0;
case(op)
4'b0000 : begin
w1 = a + b;
carry = w1[32];
out[31:0] = w1[31:0];
if((~a[31])&(~b[31])&(out[31]) || (a[31])&(b[31])&(~out[31]))
overflow = 1;
end
4'b0001 :begin
out = a - b;
if((~a[31])&(b[31])&(out[31]) || (a[31])&(~b[31])&(~out[31]))
overflow = 1;
end
4'b0010 : out = a & b;
4'b0011 : out = a | b;
4'b0100 : out = a ^ b;
4'b0101 : out = a << b[4:0];
4'b0110 : out = a >> b[4:0];
4'b0111 : out = $signed(a) >>>(b[4:0]);
4'b1000 : begin
if( $signed(a) < $signed(b))
out = 1;
else
out = 0;
end
4'b1001 : begin
if(a < b)
out = 1;
else
out = {32{1'b0}};
end
default : out = {32{1'b0}};
endcase
if(out)
zero = 0;
else
zero = 1;
negative = out[31];
end
endmodule

