`timescale 1ns / 1ps

module production_counter (
    input wire clk,
    input wire reset_count,
    input wire count_pulse,
    input wire rejected,

    output reg [15:0] total_count = 0,
    output reg [15:0] reject_count = 0,
    output wire [15:0] good_count
);

    assign good_count = total_count - reject_count;

    always @(posedge clk) begin

        if (reset_count) begin

            total_count <= 0;
            reject_count <= 0;

        end else if (count_pulse) begin

            if (total_count < 9999) begin

                total_count <= total_count + 1;

                if (rejected)
                    reject_count <= reject_count + 1;

            end
        end
    end

endmodule
