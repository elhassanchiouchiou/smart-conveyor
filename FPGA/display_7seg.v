`timescale 1ns / 1ps

module display_7seg (
    input wire clk,

    input wire [15:0] total_count,
    input wire [15:0] reject_count,

    output reg [6:0] seg,
    output reg [7:0] an,
    output wire dp
);

    reg [19:0] refresh_counter = 0;

    wire [2:0] digit_select;

    assign digit_select = refresh_counter[19:17];

    reg [3:0] digit;

    assign dp = 1'b1;

    always @(posedge clk)
        refresh_counter <= refresh_counter + 1;

    always @(*) begin

        an = 8'b11111111;
        digit = 0;

        case (digit_select)

            3'd0: begin
                an = 8'b11111110;
                digit = reject_count % 10;
            end

            3'd1: begin
                an = 8'b11111101;
                digit = (reject_count / 10) % 10;
            end

            3'd2: begin
                an = 8'b11111011;
                digit = (reject_count / 100) % 10;
            end

            3'd3: begin
                an = 8'b11110111;
                digit = (reject_count / 1000) % 10;
            end

            3'd4: begin
                an = 8'b11101111;
                digit = total_count % 10;
            end

            3'd5: begin
                an = 8'b11011111;
                digit = (total_count / 10) % 10;
            end

            3'd6: begin
                an = 8'b10111111;
                digit = (total_count / 100) % 10;
            end

            3'd7: begin
                an = 8'b01111111;
                digit = (total_count / 1000) % 10;
            end

        endcase

    end

    always @(*) begin

        case (digit)

            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;

            default: seg = 7'b1111111;

        endcase

    end

endmodule
