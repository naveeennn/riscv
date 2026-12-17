`timescale 1ns / 1ps
module ID_EXreg( 
input  clk,
input  reset,
input  insert_bubble,
input  flush,
input  regwrite_in,
input  alusrc_in,
input  memread_in,
input  memwrite_in,
input  memtoreg_in,
input  branch_in,
input  jal_in,
input  jalr_in,
input  [4:0] rs1_in,
input  [4:0] rs2_in,
input  [1:0] aluop_in,
input  [2:0] wb_mux_in,
input  [31:0]imm_in,
input  [4:0] rd_in,
input  [31:0] read_data1_in,
input  [31:0] read_data2_in,
input  [31:0] pc_in,
input  [6:0]  funct7_in,
input  [2:0]  funct3_in,
output logic regwrite_out,
output logic alusrc_out,
output logic memread_out,
output logic memwrite_out,
output logic memtoreg_out,   
output logic branch_out,     
output logic jal_out,
output logic jalr_out ,
output logic [4:0] rs1_out,
output logic [4:0] rs2_out,     
output logic [1:0] aluop_out,
output logic [2:0] wb_mux_out,       
output logic [31:0] imm_out,   
output logic [31:0] read_data1_out,
output logic [31:0] read_data2_out,
output logic [4:0] rd_out,   
output logic [31:0] pc_out,  
output logic [6:0] funct7_out,
output logic [2:0] funct3_out
    );
    
always_ff@(posedge clk)
begin

if(reset || insert_bubble || flush)
begin
    
    regwrite_out         <= 0;
    alusrc_out           <= 0;
    memread_out          <= 0;
    memwrite_out         <= 0;
    memtoreg_out         <= 0;
    branch_out           <= 0;
    jal_out              <= 0;
    jalr_out             <= 0;
    aluop_out            <= 0;
    wb_mux_out           <= 0;
    imm_out              <= 0;
    read_data1_out       <= 0;
    read_data2_out       <= 0;
    rd_out               <= 0;
    pc_out               <= 0;    
    funct7_out           <= 0;
    funct3_out           <= 0;
    rs1_out              <= 0;
    rs2_out              <= 0;
end

else 
begin

 regwrite_out         <=  regwrite_in               ;
 alusrc_out           <=   alusrc_in                ;
 memread_out          <=   memread_in               ;
 memwrite_out         <=   memwrite_in              ;
 memtoreg_out         <=   memtoreg_in              ;
 branch_out           <=   branch_in                ;
 jal_out              <=   jal_in                   ;
 jalr_out             <=   jalr_in                  ;
 aluop_out            <=   aluop_in                 ;
 wb_mux_out           <=   wb_mux_in                ;
 imm_out              <=   imm_in                   ;
 read_data1_out       <=   read_data1_in            ;
 read_data2_out       <=   read_data2_in            ;
 rd_out               <=   rd_in                    ;
 pc_out               <=   pc_in                    ;
 funct7_out           <=   funct7_in                ;
 funct3_out           <=   funct3_in                ;
 rs1_out              <=   rs1_in                   ;
 rs2_out              <=   rs2_in                   ;
 end   
 end
endmodule












