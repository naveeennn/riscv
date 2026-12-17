`timescale 1ns / 1ps
module register_file(
input clk,
input write_enable,
input [4:0] write_address,
input [4:0] read_address1,
input [4:0] read_address2,
input [31:0] write_data,
output logic [31:0] read_data1,
output logic [31:0] read_data2
    );
logic [31:0] register_file [0:31];

always_ff @(posedge clk)
begin
if(write_enable && write_address != 5'b00000)
register_file[write_address] <= write_data;
end

// Write-through bypass: if WB is writing the same register that ID is
// reading in this cycle, pass the new value straight through.
always_comb
begin
if(read_address1 == 0)
read_data1 = 0;
else if(write_enable && write_address == read_address1)
read_data1 = write_data;
else
read_data1 = register_file[read_address1];
if(read_address2 == 0)
read_data2 = 0;
else if(write_enable && write_address == read_address2)
read_data2 = write_data;
else
read_data2 = register_file[read_address2];
end

endmodule