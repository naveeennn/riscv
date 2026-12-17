`timescale 1ns / 1ps
module IF_IDreg(
input clk,
input reset,
input flush,
input ifid_write,
input  [31:0] pc_in,
input  [31:0] instruction_in,
output logic [31:0] instruction_out,
output logic [31:0]  pc_out
);

always_ff@(posedge clk)
begin

if(reset || flush)
begin
instruction_out <= 32'b0;
pc_out          <= 32'b0;
end

else if(ifid_write)
begin
pc_out <= pc_in;
instruction_out <= instruction_in;
end
else
begin
pc_out <= pc_out;
instruction_out <= instruction_out;
end

end
endmodule

