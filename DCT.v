`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/21/2026 08:58:11 AM
// Design Name: 
// Module Name: DCT
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module DCT(
    input clk,
    input reset,
    input start,
    input [7:0] INPUT_A,
    input [7:0] INPUT_B,
    output reg [20:0] OUTPUT_A,
    output reg [20:0] OUTPUT_B,
    output reg [3:0] INDEX_A,
    output reg [3:0] INDEX_B,
    output reg output_en
    );

    parameter IDLE    = 2'b00;
    parameter LOAD    = 2'b01;
    parameter COMPUTE = 2'b10;
    parameter OUTPUT  = 2'b11;

    reg [1:0] state;
    reg [2:0] cnt;
    reg compute_started;

    reg [7:0] input_data [0:15];
    wire signed [31:0] output_data [0:15];
    reg valid_in;
    wire valid_out;

    pipeline core (
        .clk(clk),
        .reset(reset),
        .valid_in(valid_in),
        .in0(input_data[0]), .in1(input_data[1]), .in2(input_data[2]), .in3(input_data[3]),
        .in4(input_data[4]), .in5(input_data[5]), .in6(input_data[6]), .in7(input_data[7]),
        .in8(input_data[8]), .in9(input_data[9]), .in10(input_data[10]), .in11(input_data[11]),
        .in12(input_data[12]), .in13(input_data[13]), .in14(input_data[14]), .in15(input_data[15]),
        .out0(output_data[0]), .out1(output_data[1]), .out2(output_data[2]), .out3(output_data[3]),
        .out4(output_data[4]), .out5(output_data[5]), .out6(output_data[6]), .out7(output_data[7]),
        .out8(output_data[8]), .out9(output_data[9]), .out10(output_data[10]), .out11(output_data[11]),
        .out12(output_data[12]), .out13(output_data[13]), .out14(output_data[14]), .out15(output_data[15]),
        .valid_out(valid_out)
    );

    wire signed [20:0] q8_out [0:15];
    genvar g;
    generate
        for (g = 0; g < 16; g = g + 1) begin : q8_conv
            assign q8_out[g] = output_data[g][20:0];
        end
    endgenerate

    reg [3:0] idx_a [0:7];
    reg [3:0] idx_b [0:7];
    initial begin
        idx_a[0] = 4'd0;  idx_b[0] = 4'd8;
        idx_a[1] = 4'd4;  idx_b[1] = 4'd12;
        idx_a[2] = 4'd2;  idx_b[2] = 4'd6;
        idx_a[3] = 4'd10; idx_b[3] = 4'd14;
        idx_a[4] = 4'd1;  idx_b[4] = 4'd3;
        idx_a[5] = 4'd5;  idx_b[5] = 4'd7;
        idx_a[6] = 4'd9;  idx_b[6] = 4'd11;
        idx_a[7] = 4'd13; idx_b[7] = 4'd15;
    end

    integer i;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            cnt <= 3'd0;
            compute_started <= 1'b0;
            output_en <= 1'b0;
            valid_in <= 1'b0;
            OUTPUT_A <= 21'sd0;
            OUTPUT_B <= 21'sd0;
            INDEX_A <= 4'd0;
            INDEX_B <= 4'd0;
            for (i = 0; i < 16; i = i + 1)
                input_data[i] <= 8'd0;
        end else begin
            valid_in <= 1'b0;
            case (state)
                IDLE: begin
                    output_en <= 1'b0;
                    compute_started <= 1'b0;
                    if (start) begin
                        input_data[0]  <= INPUT_A;
                        input_data[15] <= INPUT_B;
                        cnt <= 3'd1;
                        state <= LOAD;
                    end
                end

                LOAD: begin
                    input_data[cnt] <= INPUT_A;
                    input_data[15 - cnt] <= INPUT_B;
                    if (cnt == 3'd7) begin
                        state <= COMPUTE;
                        cnt <= 3'd0;
                        compute_started <= 1'b0;
                    end else begin
                        cnt <= cnt + 3'd1;
                    end
                end

                COMPUTE: begin
                    if (!compute_started) begin
                        valid_in <= 1'b1;
                        compute_started <= 1'b1;
                    end
                    if (valid_out) begin
                        state <= OUTPUT;
                        cnt <= 3'd0;
                    end
                end

                OUTPUT: begin
                    output_en <= 1'b1;
                    OUTPUT_A <= q8_out[idx_a[cnt]];
                    OUTPUT_B <= q8_out[idx_b[cnt]];
                    INDEX_A <= idx_a[cnt];
                    INDEX_B <= idx_b[cnt];
                    if (cnt == 3'd7) begin
                        state <= IDLE;
                        cnt <= 3'd0;
                    end else begin
                        cnt <= cnt + 3'd1;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
