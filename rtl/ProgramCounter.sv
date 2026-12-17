`timescale 1ns / 1ps

module program_counter( 
input clk,
input reset,
input pc_write,
input [31:0] next_pc,
output logic [31:0] pc
    );
    
always_ff @(posedge clk)
begin
if(reset )
pc <= 32'b0;
else if(pc_write)
pc <= next_pc;
else 
pc <= pc;
end
endmodule
