`timescale 1ns / 1ps
module RALU(
    input logic clock, w_en,
    input logic [3:0] opcode, addr_operand0, addr_operand1, addr_result,
    input logic [15:0] data_mem_data_read, instr_value,
    output logic zero_flag,
    output logic [15:0] operand0, result, operand1
    );
    
    logic [15:0] op1;
    logic [15:0] mux_op1;
    logic z;
    
    
    REGISTER_FILE REGISTER_FILE(.clock(clock),
                                .w_en(w_en),
                                .addr_operand0(addr_operand0),
                                .addr_operand1(addr_operand1),
                                .addr_result(addr_result),
                                .data_write(result),
                                .operand0(operand0),
                                .operand1(op1)
                                ); 
    ALU ALU(.opcode(opcode),
            .operand0(operand0),
            .operand1(mux_op1),
            .result(result),
            .zero(z)            
            );     
    
    always_comb begin
        case(opcode)
            4'd1: mux_op1=op1;
            4'd2: mux_op1=op1;
            4'd3: mux_op1=op1;
            4'd4: mux_op1=op1;
            4'd6: mux_op1=op1;
            4'd7: mux_op1=op1;
            4'd8: mux_op1=op1;
            4'd10: mux_op1=instr_value;
            4'd11: mux_op1=instr_value;
            4'd12: mux_op1=instr_value; 
            4'd13: mux_op1=0;
            4'd14: mux_op1=data_mem_data_read;   
            default: mux_op1=0;               
        endcase           
    end
    
    always_ff @(posedge clock) begin
        zero_flag<=z;
    end
    
    assign operand1=mux_op1;                                      
    
endmodule
