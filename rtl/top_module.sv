`timescale 1ns / 1ps  
module top_module(  
input clk,
input reset,
output logic [31:0] write_data,
output  [31:0] pc,
output  [31:0] instruction,
output  [31:0] aluresult_out_memwb,
output  [31:0] dm_out_memwb,
output  [4:0]  rd_out_memwb
); 

//IF-ID REGISTER DECLARATION
logic flush;
logic ifid_write;
logic [31:0] instruction_out;
logic [31:0] pc_out;

//ID=EX REGISTER DECALRATION
logic insert_bubble;
logic regwrite;
logic alusrc;
logic memread;
logic memwrite;
logic memtoreg;
logic branch;
logic jalr;
logic jal; 
logic [4:0] rs1; 
logic [4:0] rs2;
logic [1:0] aluop;
logic [2:0] wb_mux;
logic [31:0] imm;
logic [4:0] rd;
logic [31:0] read_data1;
logic [31:0] read_data2; 
logic [6:0] funct7;
logic [2:0] funct3;
logic regwrite_out;         
logic alusrc_out;         
logic memread_out;
logic memwrite_out;         
logic memtoreg_out;         
logic branch_out;
logic jalr_out;
logic jal_out;   
logic [4:0] rs1_out;
logic [4:0] rs2_out;
logic [1:0] aluop_out;
logic [2:0] wb_mux_out; 
logic [31:0] imm_out;
logic [31:0] read_data1_out;
logic [31:0] read_data2_out;
logic [4:0] rd_out; 
logic [31:0] pc_out_idex;       
logic [6:0] funct7_out;     
logic [2:0] funct3_out;

//EX-MEM REGISTER DECLARATION
logic [31:0] alu_result;
logic [31:0] address1;
logic regwrite_out_exmem;
logic [2:0] wb_mux_out_exmem;
logic  memread_out_exmem;  
logic  memwrite_out_exmem; 
logic  [4:0] rd_out_exmem;      
logic  memtoreg_out_exmem;
logic  [31:0] aluresult_out;
logic  [31:0] pc_fourout;
logic  [31:0] in2_out;
logic [31:0] imm_out_exmem;
logic [31:0] address1_exmem;

//MEM - WB REGISTER
logic [31:0] dm_out;
logic regwrite_out_memwb;
logic [2:0] wb_mux_out_memwb;
logic  memtoreg_out_memwb;
logic [31:0] pc_fourout_memwb;
logic [31:0] imm_out_memwb;  
logic [31:0] address1_memwb;

logic [3:0] op_out;
logic [2:0] type1;
logic [31:0] next_pc;
logic [6:0] opcode;
logic pc_write;
logic [31:0] address4;


logic [31:0] in2;
logic [31:0] in1;
logic carry;
logic zero;
logic overflow;
logic negative;
logic [7:0] dm_address;
logic branch_taken;
logic [31:0] pc_four;
logic [31:0] pc_seq;
logic [31:0] address3;
logic [4:0] rs1_ifid;
logic [4:0] rs2_ifid;          
logic [31:0] alu_input2;
logic [31:0] address2;
logic [1:0] forward_A;
logic [1:0] forward_B;
logic [31:0] exmem_fwd;   // value the instruction in EX/MEM will write back

localparam logic [1:0]  ID_EX = 2'b00;
localparam logic [1:0]  EX_MEM = 2'b01;
localparam logic [1:0]  MEM_WB = 2'b10;
localparam logic [31:0] four = 32'd4;

assign dm_address = aluresult_out[7:0];
assign opcode = instruction_out[6:0];
assign funct3 = instruction_out[14:12];
assign funct7 = instruction_out[31:25];
assign rd     = instruction_out[11:7];
assign rs1    = instruction_out[19:15];
assign rs2    = instruction_out[24:20];
assign rs1_ifid    = instruction_out[19:15];
assign rs2_ifid    = instruction_out[24:20];
assign alu_input2  = (alusrc_out)? imm_out : in2;
assign next_pc     = (jalr_out) ? address4 : (jal_out)? address1 : address2;
assign address2    = (branch_taken)? address1 : pc_seq;
assign address4    = address3 & ~1;

always_comb
begin

write_data = 32'b0;

case(wb_mux_out_memwb)
3'b000: write_data  = aluresult_out_memwb;
3'b001: write_data  = dm_out_memwb;
3'b010: write_data  = pc_fourout_memwb;
3'b101: write_data  = address1_memwb;
3'b100: write_data  = imm_out_memwb;
endcase

// EX/MEM forward value must match what WB will write, not always the ALU
// result (LUI -> imm, AUIPC -> pc+imm, JAL/JALR -> pc+4). Loads (001) never
// forward from EX/MEM: the load-use stall covers them.
case(wb_mux_out_exmem)
3'b010:  exmem_fwd = pc_fourout;
3'b101:  exmem_fwd = address1_exmem;
3'b100:  exmem_fwd = imm_out_exmem;
default: exmem_fwd = aluresult_out;
endcase

in1 = read_data1_out;
case(forward_A)
ID_EX: in1 = read_data1_out;
EX_MEM: in1 = exmem_fwd;
MEM_WB: in1 = write_data;
endcase

in2 = read_data2_out;
case(forward_B)
ID_EX: in2 = read_data2_out;
EX_MEM: in2 = exmem_fwd;
MEM_WB: in2 = write_data;
endcase

end

program_counter u1(.clk(clk),.reset(reset),.pc_write(pc_write),.next_pc(next_pc),.pc(pc));
instruct_mem u2(.pc(pc),.instruction(instruction));
IF_IDreg a1(clk,reset,flush,ifid_write,pc,instruction,instruction_out,pc_out);
cntrl_unit u3(opcode,regwrite,alusrc,memread,memwrite,memtoreg,branch,jal,jalr,aluop,type1,wb_mux);
im_gen u4(reset,type1,instruction_out,imm);
register_file u6(clk,regwrite_out_memwb,rd_out_memwb,rs1,rs2,write_data,read_data1,read_data2);
ID_EXreg a2(
clk,reset,insert_bubble,flush,regwrite,alusrc,memread,memwrite,memtoreg,branch,jal,jalr,rs1,rs2,aluop,
wb_mux,imm,rd,read_data1,read_data2,pc_out,funct7,funct3,
//output
regwrite_out,alusrc_out,memread_out,memwrite_out,memtoreg_out,branch_out,
jal_out,jalr_out,rs1_out,rs2_out,aluop_out,wb_mux_out,imm_out,read_data1_out,
read_data2_out,rd_out,pc_out_idex,funct7_out,funct3_out
);
alu_control u5(funct7_out,funct3_out,aluop_out,op_out);
forwarding_unit h1(regwrite_out_exmem,regwrite_out_memwb,rd_out_exmem,rd_out_memwb,rs1_out,rs2_out,forward_A,forward_B);
hazard_detection h2(memread_out,rd_out,rs1_ifid,rs2_ifid,pc_write,ifid_write,insert_bubble);
flush_logic h3(branch_taken,jal_out,jalr_out,flush);
alu u7(in1,alu_input2,op_out,alu_result,carry,zero,overflow,negative);
EX_MEMreg a3(clk,reset,regwrite_out,wb_mux_out,memread_out,memwrite_out,memtoreg_out,rd_out,
in2,pc_four,alu_result,imm_out,address1,regwrite_out_exmem,wb_mux_out_exmem,memread_out_exmem,memwrite_out_exmem,
memtoreg_out_exmem,rd_out_exmem,in2_out,pc_fourout,aluresult_out,imm_out_exmem,address1_exmem
);
data_count u8(clk,dm_address,memread_out_exmem,memwrite_out_exmem,in2_out,dm_out);
MEM_WBreg a4(clk,reset,regwrite_out_exmem,wb_mux_out_exmem,memtoreg_out_exmem,aluresult_out,dm_out,
pc_fourout,rd_out_exmem,imm_out_exmem,address1_exmem,regwrite_out_memwb,wb_mux_out_memwb,memtoreg_out_memwb,
aluresult_out_memwb,pc_fourout_memwb,dm_out_memwb,rd_out_memwb,imm_out_memwb,address1_memwb);
branch_com u9(in1,in2,branch_out,funct3_out,branch_taken);
adder u10(pc_out_idex,imm_out,address1);
adder u11(pc_out_idex,four,pc_four);
adder u12(in1,imm_out,address3);
adder u13(pc,four,pc_seq);
endmodule