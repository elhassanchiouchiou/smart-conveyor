`timescale 1ns/1ps
module conveyor_top(input wire CLK100MHZ,BTNU,BTND,BTNC,input wire [3:0] SW,output reg [15:0] LED,output wire [6:0] seg,output wire [7:0] an,output wire dp,UART_TX);
wire clk=CLK100MHZ;
wire start_clean,stop_clean,reset_clean,start_pulse,stop_pulse,reset_pulse;
debounce BTN_START(clk,BTNU,start_clean,start_pulse);
debounce BTN_STOP(clk,BTND,stop_clean,stop_pulse);
debounce BTN_RESET(clk,BTNC,reset_clean,reset_pulse);
wire sensor_entry,sensor_exit,quality_bad,entry_pulse,exit_pulse;
debounce SENSOR_ENTRY(clk,SW[0],sensor_entry,entry_pulse);
debounce SENSOR_EXIT(clk,SW[1],sensor_exit,exit_pulse);
debounce SENSOR_QUALITY(.clk(clk),.button(SW[2]),.clean(quality_bad),.pulse());
reg emergency_meta=0,emergency_stop=0;
always @(posedge clk) begin emergency_meta<=SW[3]; emergency_stop<=emergency_meta; end
localparam IDLE=2'd0,RUN=2'd1,FAULT=2'd2;
reg [1:0] state=IDLE;
wire jam_fault,reject_active,product_pending;
wire fault_ack=(state==FAULT)&&reset_pulse&&!emergency_stop;
always @(posedge clk) begin
 if(emergency_stop) state<=FAULT;
 else if(fault_ack) state<=IDLE;
 else if(jam_fault) state<=FAULT;
 else case(state)
 IDLE: if(start_pulse&&!stop_clean&&!reset_clean) state<=RUN;
 RUN: if(stop_clean||reset_pulse) state<=IDLE;
 FAULT: state<=FAULT;
 default: state<=FAULT;
 endcase
end
wire run_enable=(state==RUN)&&!emergency_stop&&!stop_clean&&!reset_pulse&&!jam_fault;
wire reset_cycle=fault_ack||((state==IDLE)&&reset_pulse);
wire reset_count=(state==IDLE)&&reset_pulse&&!emergency_stop;
wire count_pulse,rejected;
sorting_controller SORTING(.clk(clk),.run_enable(run_enable),.reset_cycle(reset_cycle),.entry_pulse(entry_pulse),.exit_pulse(exit_pulse),.quality_bad(quality_bad),.count_pulse(count_pulse),.rejected(rejected),.product_pending(product_pending),.reject_active(reject_active),.jam_fault(jam_fault));
wire [15:0] total_count,reject_count,good_count;
production_counter COUNTERS(.clk(clk),.reset_count(reset_count),.count_pulse(count_pulse),.rejected(rejected),.total_count(total_count),.reject_count(reject_count),.good_count(good_count));
display_7seg DISPLAY(.clk(clk),.total_count(total_count),.reject_count(reject_count),.seg(seg),.an(an),.dp(dp));
wire motor_on=run_enable&&!reject_active;
always @(*) begin
 LED=0; LED[0]=motor_on; LED[1]=reject_active; LED[2]=sensor_entry; LED[3]=sensor_exit; LED[4]=quality_bad; LED[5]=product_pending; LED[6]=jam_fault; LED[7]=emergency_stop; LED[11]=(total_count==9999); LED[12]=(state==IDLE); LED[13]=(state==RUN)&&!emergency_stop&&!jam_fault; LED[14]=(state==FAULT)||emergency_stop||jam_fault; LED[15]=1;
end
scada_streamer STREAM(.clk(clk),.total(total_count),.rejects(reject_count),.flags(LED),.tx(UART_TX));
endmodule
