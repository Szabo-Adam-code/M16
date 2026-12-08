`timescale 1ns / 1ps
module Procesor(
    input logic clock, reset,
    input logic [31:0] instr_mem_data_read,
    input logic [15:0] data_mem_data_read,
    output logic [15:0] data_mem_addr_read, data_mem_addr_write, data_mem_data_write,
    output logic [7:0] instr_mem_addr_read,
    output logic data_mem_w_en
    );
    
    logic ralu_w_en, pc_en, do_jump, zero_flag;
    logic [3:0] opcode;
    
    assign opcode = instr_mem_data_read[31:28];
    
    assign ralu_w_en = (opcode == 1) || (opcode ==  2) ||
                       (opcode == 3) || (opcode ==  4) ||
                       (opcode == 6) || (opcode ==  7) ||
                       (opcode == 8) || (opcode ==  10) || (opcode == 14);
    assign pc_en = (opcode != 15);                     
    assign do_jump = (opcode == 11) || ((opcode == 12) && (zero_flag==1));
    assign data_mem_w_en = (opcode ==13);
    
    RALU RALU (.clock( clock ),
               .w_en( ralu_w_en ),
               .opcode( opcode ),
               .addr_operand0( instr_mem_data_read[23:20] ),
               .addr_operand1( instr_mem_data_read[19:16] ),
               .addr_result( instr_mem_data_read[27:24] ),
               .data_mem_data_read( data_mem_data_read ),
               .instr_value( instr_mem_data_read[15:0] ),
               .zero_flag( zero_flag ),
               .operand0( data_mem_addr_read ),
               .result( data_mem_data_write ),
               .operand1( data_mem_addr_write )
               );
               
    always_ff @(posedge clock) begin
        if(reset == 1)
            instr_mem_addr_read <= 0;
        else 
            if(pc_en == 1) begin    
                if(do_jump == 1)
                    instr_mem_addr_read <= data_mem_data_write [7:0];
                else 
                    instr_mem_addr_read <= instr_mem_addr_read +1;
                
            end
        
    end               
                   
    
endmodule
