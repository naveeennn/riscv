`timescale 1ns / 1ps
module hazard_detection(
input memread_idex,
input [4:0] rd_idex,
input [4:0] rs1,
input [4:0] rs2,
output logic pc_write,
output logic ifid_write,
output logic insert_bubble
);

always_comb
begin
if(memread_idex && rd_idex != 5'b00000 && (rs1 == rd_idex || rs2 == rd_idex))
begin
pc_write = 0;
ifid_write = 0;
insert_bubble = 1;
end
else
begin
pc_write = 1;
ifid_write = 1;
insert_bubble = 0;
end
end  
endmodule

