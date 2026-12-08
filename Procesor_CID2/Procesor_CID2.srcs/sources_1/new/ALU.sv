`timescale 1ns / 1ps
module ALU(
    input logic [3:0] opcode, 
    input logic [15:0] operand0, operand1,
    output logic [15:0] result,
    output logic zero
    );
    always_comb begin
        case(opcode)
            4'd1: result=operand0 + operand1;
            4'd2: result=operand0 - operand1;
            4'd3: result=operand0 * operand1;
            4'd4: result=operand1 >> 1;
            4'd6: result=operand0 & operand1;
            4'd7: result=operand0 | operand1;
            4'd8: result=operand0 ^ operand1;
            4'd10: result=operand1;
            4'd11: result=operand1;
            4'd12:begin
                    if(zero==1) result=operand1;
                    else result=0;
                  end 
            4'd13: result=operand0;
            4'd14: result=operand1;   
            default: result=0;               
        endcase           
    end
    
    assign zero = (result==0);    
    
endmodule
