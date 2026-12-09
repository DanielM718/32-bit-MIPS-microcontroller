module Register (
  input wire clk,          // Clock input
  input wire rst_n,        // Reset input (low active)
  input wire [4:0] Ra,     // first register input (5-bit address)
  input wire [4:0] Rb,     //second register input 
  input wire [4:0] Rw,     //dst register address
  input wire [31:0] bus_w , // write data 
  input wire regWrite,      //write enable

  output wire [31:0] bus_a,  //read data port 1
  output wire [31:0] bus_b   //read data port 2
);

integer i;



// Internal memory array
reg [31:0] register_mem [31:0];


assign bus_a = (Ra==0)?32'b0 : register_mem[Ra];
assign bus_b = (Rb==0)?32'b0 : register_mem[Rb];



always @(posedge clk or  negedge rst_n) begin
	if (rst_n == 1'b0)begin
		for(i = 0; i < 32; i = i + 1) register_mem[i][31:0] <= 0;
    	end 
	else begin
	// Write operation
     		 if (regWrite && Rw!=0) begin
			 	register_mem[Rw]<= bus_w;
		 end 
		
      	end 
end

endmodule