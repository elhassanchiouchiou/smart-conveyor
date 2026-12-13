`timescale 1ns / 1ps

module debounce (
    input wire clk,
    input wire button,

    output reg clean = 0,
    output reg pulse = 0
);

    reg sync_0 = 0;
    reg sync_1 = 0;

    reg [20:0] counter = 0;

    localparam LIMIT = 1999999;

    always @(posedge clk) begin

        sync_0 <= button;
        sync_1 <= sync_0;

        pulse <= 0;

        if (sync_1 == clean) begin

            counter <= 0;

        end else begin

            if (counter == LIMIT) begin

                clean <= sync_1;
                counter <= 0;

                if (sync_1)
                    pulse <= 1;

            end else begin

                counter <= counter + 1;

            end

        end

    end

endmodule
