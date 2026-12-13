`timescale 1ns/1ps
module uart_tx(input wire clk,start,input wire [7:0] data,output reg tx=1,output reg busy=0,done=0);
reg [9:0] sh=10'h3ff; reg [9:0] tick=0; reg [3:0] bitno=0;
always @(posedge clk) begin
 done<=0;
 if(!busy) begin tx<=1; if(start) begin sh<={1'b1,data,1'b0}; tx<=0; busy<=1; tick<=0; bitno<=0; end end
 else if(tick==867) begin tick<=0; if(bitno==9) begin busy<=0; done<=1; tx<=1; end else begin bitno<=bitno+1; tx<=sh[1]; sh<={1'b1,sh[9:1]}; end end
 else tick<=tick+1;
end
endmodule
