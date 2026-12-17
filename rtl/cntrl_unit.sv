`timescale 1ns / 1ps
module cntrl_unit(  
input [6:0] opcode,
output logic regwire,
output logic alusrc,
output logic memread,
output logic memwrite,
output logic memtoreg,
output logic branch,
output logic jal,
output logic jalr,
output logic [1:0] aluop,
output logic [2:0] type1,
output logic [2:0] wb_mux
    ); 
    
 localparam logic [6:0] R_type1 = 7'b0110011;
 localparam logic [6:0] I_type1 = 7'b0010011;
 localparam logic [6:0] LOAD   = 7'b0000011;
 localparam logic [6:0] STORE  = 7'b0100011;
 localparam logic [6:0] BRANCH = 7'b1100011;
 localparam logic [6:0] JAL    = 7'b1101111;
 localparam logic [6:0] JALR   = 7'b1100111;
 localparam logic [6:0] AUIPC  = 7'b0010111;
 localparam logic [6:0] LUI    = 7'b0110111; 
                  
 always_comb
 begin
 
 regwire = 1'b0;
 alusrc  = 1'b0;
 memread = 1'b0;
 memwrite= 1'b0;
 memtoreg= 1'b0;
 branch  = 1'b0;  
 jal     = 1'b0;
 jalr    = 1'b0;
 aluop   = 2'b00;
 type1   = 3'b000;
 wb_mux  = 3'b111;
 
 case(opcode)
 R_type1: begin
 regwire = 1'b1;
 alusrc  = 1'b0;
 memread = 1'b0;
 memwrite= 1'b0;
 memtoreg= 1'b0;
 branch  = 1'b0;  
 jal     = 1'b0;
 jalr    = 1'b0;
 aluop   = 2'b10;
 type1    = 3'b000;
 wb_mux  = 3'b000;
 end
 
 I_type1: begin
 regwire = 1'b1;
 alusrc  = 1'b1;
 memread = 1'b0;
 memwrite= 1'b0;
 memtoreg= 1'b0;
 branch  = 1'b0;  
 jal     = 1'b0;
 jalr    = 1'b0;
 aluop   = 2'b11;
 type1    = 3'b001;
 wb_mux  = 3'b000;
 end
 
 LOAD: begin
 regwire = 1'b1;
 alusrc  = 1'b1;
 memread = 1'b1;
 memwrite= 1'b0;
 memtoreg= 1'b1;
 branch  = 1'b0;  
 jal     = 1'b0;
 jalr    = 1'b0;
 aluop   = 2'b00;
 type1    = 3'b001;
 wb_mux  = 3'b001;
 end
 
 STORE: begin
 regwire = 1'b0;
 alusrc  = 1'b1;
 memread = 1'b0;
 memwrite= 1'b1;
 memtoreg= 1'b0;
 branch  = 1'b0;  
 jal     = 1'b0;
 jalr    = 1'b0;
 aluop   = 2'b00;
 type1    = 3'b010;
 wb_mux  = 3'b111;
 end
 
 JAL: begin
 regwire = 1'b1;
 alusrc  = 1'b0;
 memread = 1'b0;
 memwrite= 1'b0;
 memtoreg= 1'b0;
 branch  = 1'b0;  
 jal     = 1'b1;
 jalr    = 1'b0;
 aluop   = 2'b00;
 type1    = 3'b101;
 wb_mux  = 3'b010;
 end
 
 JALR: begin
 regwire = 1'b1;
 alusrc  = 1'b1;
 memread = 1'b0;
 memwrite= 1'b0;
 memtoreg= 1'b0;
 branch  = 1'b0;  
 jal     = 1'b0;
 jalr    = 1'b1;
 aluop   = 2'b00;
 type1    = 3'b001;
 wb_mux  = 3'b010;
 end
 
 BRANCH: begin
 regwire = 1'b0;
 alusrc  = 1'b0;
 memread = 1'b0;
 memwrite= 1'b0;
 memtoreg= 1'b0;
 branch  = 1'b1;  
 jal     = 1'b0;
 jalr    = 1'b0;
 aluop   = 2'b01;
 type1    = 3'b011;
 wb_mux  = 3'b111;
 end
 
 AUIPC: begin
 regwire = 1'b1;  
 alusrc  = 1'b1;  
 memread = 1'b0;  
 memwrite= 1'b0;  
 memtoreg= 1'b0;  
 branch  = 1'b0;  
 jal     = 1'b0;  
 jalr    = 1'b0;  
 aluop   = 2'b00; 
 type1    = 3'b110;
 wb_mux  = 3'b101; 
 end
 
 LUI: begin
 regwire = 1'b1;  
 alusrc  = 1'b1;  
 memread = 1'b0;  
 memwrite= 1'b0;  
 memtoreg= 1'b0;  
 branch  = 1'b0;  
 jal     = 1'b0;  
 jalr    = 1'b0;  
 aluop   = 2'b00; 
 type1    = 3'b110;
 wb_mux  = 3'b100; 
 end
 
 default: begin
 regwire = 1'b0;
 alusrc  = 1'b0;
 memread = 1'b0;
 memwrite= 1'b0;
 memtoreg= 1'b0;
 branch  = 1'b0;  
 jal     = 1'b0;
 jalr    = 1'b0;
 aluop   = 2'b00;
 type1    = 3'b000;
 wb_mux  = 3'b000;
 
 end
 endcase
 end 
 endmodule
