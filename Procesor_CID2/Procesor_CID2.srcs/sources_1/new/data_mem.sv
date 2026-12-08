`timescale 1ns / 1ps

module data_mem(
    input logic clock, w_en,
    input logic [15:0] addr_read, addr_write, data_write,
    output logic [15:0] data_read
    );
    
    logic [15:0] mem [0:2**16 - 1];
    
    assign data_read = mem[addr_read];
    
    always_ff @(posedge clock) begin
        if(w_en) mem [ addr_write ] <= data_write;
    end
    
endmodule
