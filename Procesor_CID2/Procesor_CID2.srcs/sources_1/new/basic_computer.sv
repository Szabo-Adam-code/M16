`timescale 1ns / 1ps
module basic_computer(
    input logic clock, reset
    );
    logic w_write_en;
    logic [7:0] w_instr_mem_addr_read;
    logic [31:0] w_instr_mem_data_read;
    logic [15:0] w_data_mem_addr_read, w_data_mem_addr_write, 
                 w_data_mem_data_write, w_data_mem_data_read;
    
    instr_mem instr_mem(.addr_read(w_instr_mem_addr_read),
                         .data_read(w_instr_mem_data_read)
                         );
                         
    data_mem data_mem(.clock(clock),
                      .w_en(w_write_en),
                      .addr_read(w_data_mem_addr_read),
                      .addr_write(w_data_mem_addr_write),
                      .data_write(w_data_mem_data_write),
                      .data_read(w_data_mem_data_read)
                      );          
                      
    Procesor Procesor(.clock(clock),
                      .reset(reset),
                      .instr_mem_data_read(w_instr_mem_data_read),
                      .data_mem_data_read(w_data_mem_data_read),
                      .data_mem_addr_read(w_data_mem_addr_read),
                      .data_mem_addr_write(w_data_mem_addr_write),
                      .data_mem_data_write(w_data_mem_data_write),
                      .instr_mem_addr_read(w_instr_mem_addr_read),
                      .data_mem_w_en(w_write_en)
                      );
                                                           
    
endmodule
