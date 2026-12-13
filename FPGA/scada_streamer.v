`timescale 1ns/1ps
module scada_streamer(input wire clk,input wire [15:0] total,rejects,flags,output wire tx);
reg [23:0] timer=0; reg [15:0] seq=0; reg [7:0] packet[0:10]; reg [3:0] idx=0; reg [1:0] state=0; reg start=0; reg [7:0] data=0; wire busy,done;
uart_tx U(.clk(clk),.start(start),.data(data),.tx(tx),.busy(busy),.done(done));
always @(posedge clk) begin
 start<=0;
 if(timer==9999999) timer<=0; else timer<=timer+1;
 case(state)
 0: if(timer==9999999) begin
 packet[0]<=8'haa; packet[1]<=8'h55; packet[2]<=seq[7:0]; packet[3]<=seq[15:8]; packet[4]<=total[7:0]; packet[5]<=total[15:8]; packet[6]<=rejects[7:0]; packet[7]<=rejects[15:8]; packet[8]<=flags[7:0]; packet[9]<=flags[15:8]; packet[10]<=seq[7:0]^seq[15:8]^total[7:0]^total[15:8]^rejects[7:0]^rejects[15:8]^flags[7:0]^flags[15:8]; seq<=seq+1; idx<=0; state<=1; end
 1: if(!busy) begin data<=packet[idx]; start<=1; state<=2; end
 2: if(done) begin if(idx==10) state<=0; else begin idx<=idx+1; state<=1; end end
 default: state<=0;
 endcase
end
endmodule
