module counter (

input wire clk, 
input wire rst_n, 

input wire [31:0] next_pc, 

output wire [31:0] current_pc, 



);

// if rst goes low (00) then pc goes low 
