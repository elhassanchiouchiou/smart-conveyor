`timescale 1ns / 1ps

module sorting_controller #(
    parameter JAM_CYCLES = 1500000000,
    parameter REJECT_CYCLES = 100000000
)(
    input wire clk,
    input wire run_enable,
    input wire reset_cycle,

    input wire entry_pulse,
    input wire exit_pulse,
    input wire quality_bad,

    output reg count_pulse = 0,
    output reg rejected = 0,

    output wire product_pending,
    output wire reject_active,

    output reg jam_fault = 0
);

    localparam WAIT_PRODUCT = 2'd0;
    localparam TRANSPORT    = 2'd1;
    localparam REJECT       = 2'd2;
    localparam BLOCKED      = 2'd3;

    reg [1:0] state = WAIT_PRODUCT;

    reg [31:0] timer = 0;

    assign product_pending = (state == TRANSPORT);

    assign reject_active =
        (state == REJECT) &&
        run_enable &&
        !jam_fault;

    always @(posedge clk) begin

        count_pulse <= 0;

        if (reset_cycle) begin

            state <= WAIT_PRODUCT;
            timer <= 0;
            jam_fault <= 0;
            rejected <= 0;

        end else if (run_enable && !jam_fault) begin

            case (state)

                // X0: Waiting for product

                WAIT_PRODUCT: begin

                    timer <= 0;

                    if (entry_pulse) begin

                        state <= TRANSPORT;

                    end

                end

                // X1: Product transportation

                TRANSPORT: begin

                    if (exit_pulse) begin

                        count_pulse <= 1;
                        rejected <= quality_bad;
                        timer <= 0;

                        if (quality_bad)
                            state <= REJECT;
                        else
                            state <= WAIT_PRODUCT;

                    end else if (
                        timer >= JAM_CYCLES - 1
                    ) begin

                        jam_fault <= 1;
                        state <= BLOCKED;
                        timer <= 0;

                    end else begin

                        timer <= timer + 1;

                    end

                end

                // X2: Reject actuator

                REJECT: begin

                    if (
                        timer >= REJECT_CYCLES - 1
                    ) begin

                        timer <= 0;
                        state <= WAIT_PRODUCT;

                    end else begin

                        timer <= timer + 1;

                    end

                end

                // X3: Jam detected

                BLOCKED: begin

                    jam_fault <= 1;

                end

                default: begin

                    jam_fault <= 1;
                    state <= BLOCKED;

                end

            endcase

        end

    end

endmodule
