`timescale 1ns / 1ps
module REGISTER_FILE(
    input logic clock, w_en,
    input logic [3:0] addr_operand0, addr_operand1, addr_result,
    input logic [15:0] data_write,
    output logic [15:0] operand0, operand1
    );
    logic [15:0] mem [0:15];
    assign operand0 = mem[addr_operand0];
    assign operand1 = mem[addr_operand1];
    
    always_ff @(posedge clock) begin
        if(w_en==1) mem[addr_result] <= data_write;
        
    end
    
endmodule
