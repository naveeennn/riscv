`timescale 1ns / 1ps
module flush_logic(
input branch_taken,
input jal,
input jalr,
output logic flush
);

always_comb
begin
if (branch_taken || jal ||jalr)
flush = 1;
else
flush = 0;
end
endmodule

