`timescale 1ns / 1ps

module instr_mem(
    input logic [7:0] addr_read,
    output logic [31:0] data_read 
    );
    
    logic [31:0] mem [0:255];
    
    assign data_read=mem [ addr_read ];
    
endmodule
