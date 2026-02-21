`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/21/2026 08:58:11 AM
// Design Name: 
// Module Name: pipeline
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


module pipeline(
    input clk,
    input reset,
    input valid_in,
    input [7:0] in0, in1, in2, in3, in4, in5, in6, in7, in8, in9, in10, in11, in12, in13, in14, in15,
    output signed [31:0] out0, out1, out2, out3, out4, out5, out6, out7, out8, out9, out10, out11, out12, out13, out14, out15,
    output valid_out
    );
    
    parameter signed [15:0] C_PI4 = 16'sd362;
    parameter signed [15:0] C_PI8 = 16'sd473;
    parameter signed [15:0] C_3PI8 = 16'sd196;
    parameter signed [15:0] C_PI16 = 16'sd502;
    parameter signed [15:0] C_3PI16 = 16'sd426;
    parameter signed [15:0] C_5PI16 = 16'sd284;
    parameter signed [15:0] C_7PI16 = 16'sd100;
    
    reg [3:0] valid_sr;
    always @(posedge clk or posedge reset) begin
        if (reset) valid_sr <= 4'b0;
        else valid_sr <= {valid_sr[2:0], valid_in};
    end
    assign valid_out = valid_sr[3];
    
    wire signed [31:0] extend_in [15:0];
    assign extend_in[0] = {16'b0, in0, 8'b0}; assign extend_in[1] = {16'b0, in1, 8'b0};
    assign extend_in[2] = {16'b0, in2, 8'b0}; assign extend_in[3] = {16'b0, in3, 8'b0};
    assign extend_in[4] = {16'b0, in4, 8'b0}; assign extend_in[5] = {16'b0, in5, 8'b0};
    assign extend_in[6] = {16'b0, in6, 8'b0}; assign extend_in[7] = {16'b0, in7, 8'b0};
    assign extend_in[8] = {16'b0, in8, 8'b0}; assign extend_in[9] = {16'b0, in9, 8'b0};
    assign extend_in[10] = {16'b0, in10, 8'b0}; assign extend_in[11] = {16'b0, in11, 8'b0};
    assign extend_in[12] = {16'b0, in12, 8'b0}; assign extend_in[13] = {16'b0, in13, 8'b0};
    assign extend_in[14] = {16'b0, in14, 8'b0}; assign extend_in[15] = {16'b0, in15, 8'b0};
    
    wire signed [31:0] c1_top [0:7];
    wire signed [31:0] c1_bot [0:7];
    assign c1_top[0] = extend_in[0] + extend_in[15]; assign c1_bot[0] = extend_in[0] - extend_in[15];
    assign c1_top[1] = extend_in[1] + extend_in[14]; assign c1_bot[1] = extend_in[1] - extend_in[14];
    assign c1_top[2] = extend_in[2] + extend_in[13]; assign c1_bot[2] = extend_in[2] - extend_in[13];
    assign c1_top[3] = extend_in[3] + extend_in[12]; assign c1_bot[3] = extend_in[3] - extend_in[12];
    assign c1_top[4] = extend_in[4] + extend_in[11]; assign c1_bot[4] = extend_in[4] - extend_in[11];
    assign c1_top[5] = extend_in[5] + extend_in[10]; assign c1_bot[5] = extend_in[5] - extend_in[10];
    assign c1_top[6] = extend_in[6] + extend_in[9]; assign c1_bot[6] = extend_in[6] - extend_in[9];
    assign c1_top[7] = extend_in[7] + extend_in[8]; assign c1_bot[7] = extend_in[7] - extend_in[8];
    
    // Pipeline register r1
    reg signed [31:0] r1_top [0:7];
    reg signed [31:0] r1_bot [0:7];
    integer i;
    always @(posedge clk) begin
        for (i = 0; i < 8; i = i + 1) begin
            r1_top[i] <= c1_top[i];
            r1_bot[i] <= c1_bot[i];
        end
    end
    
    // Stage 2 -> 8 Point Decimation
    wire signed [31:0] c2_dct2_4 [0:3];
    wire signed [31:0] c2_dct4_4 [0:3];
    assign c2_dct2_4[0] = r1_top[0] + r1_top[7]; assign c2_dct4_4[0] = r1_top[0] - r1_top[7];
    assign c2_dct2_4[1] = r1_top[1] + r1_top[6]; assign c2_dct4_4[1] = r1_top[1] - r1_top[6];
    assign c2_dct2_4[2] = r1_top[2] + r1_top[5]; assign c2_dct4_4[2] = r1_top[2] - r1_top[5];
    assign c2_dct2_4[3] = r1_top[3] + r1_top[4]; assign c2_dct4_4[3] = r1_top[3] - r1_top[4];
    
    wire signed [31:0] c2_b_top [0:3];
    wire signed [31:0] c2_b_bot [0:3];
    block3 #(.coeff(C_PI4)) b_l2 (
        .top0(r1_bot[0]), .top1(r1_bot[1]), .top2(r1_bot[2]), .top3(r1_bot[3]),
        .bot0(r1_bot[4]), .bot1(r1_bot[5]), .bot2(r1_bot[6]), .bot3(r1_bot[7]),
        .top_out0(c2_b_top[0]), .top_out1(c2_b_top[1]), .top_out2(c2_b_top[2]), .top_out3(c2_b_top[3]),
        .bot_out0(c2_b_bot[0]), .bot_out1(c2_b_bot[1]), .bot_out2(c2_b_bot[2]), .bot_out3(c2_b_bot[3])
    );
    
    // Pipeline register r2
    reg signed [31:0] r2_dct2_4 [0:3];
    reg signed [31:0] r2_dct4_4 [0:3];
    reg signed [31:0] r2_b_top [0:3];
    reg signed [31:0] r2_b_bot [0:3];
    always @(posedge clk) begin
        for (i = 0; i < 4; i = i + 1) begin
            r2_dct2_4[i] <= c2_dct2_4[i];
            r2_dct4_4[i] <= c2_dct4_4[i];
            r2_b_top[i] <= c2_b_top[i];
            r2_b_bot[i] <= c2_b_bot[i];
        end
    end

    // Stage 3 -> 4 Point Decimation
    wire signed [31:0] c3_dct2_2 [0:1];
    wire signed [31:0] c3_dct4_2 [0:1];
    assign c3_dct2_2[0] = r2_dct2_4[0] + r2_dct2_4[3]; assign c3_dct4_2[0] = r2_dct2_4[0] - r2_dct2_4[3];
    assign c3_dct2_2[1] = r2_dct2_4[1] + r2_dct2_4[2]; assign c3_dct4_2[1] = r2_dct2_4[1] - r2_dct2_4[2];
    
    wire signed [31:0] c3_d44_top [0:1];
    wire signed [31:0] c3_d44_bot [0:1];
    block2 #(.coeff(C_PI4)) b_l3_d44 (
        .top0(r2_dct4_4[0]), .top1(r2_dct4_4[1]),
        .bot0(r2_dct4_4[2]), .bot1(r2_dct4_4[3]),
        .top_out0(c3_d44_top[0]), .top_out1(c3_d44_top[1]),
        .bot_out0(c3_d44_bot[0]), .bot_out1(c3_d44_bot[1])
    );

    wire signed [31:0] c3_top1 [0:1];
    wire signed [31:0] c3_top2 [0:1];
    block2 #(.coeff(C_PI8)) b_l3_top (
        .top0(r2_b_top[0]), .top1(r2_b_top[1]),
        .bot0(r2_b_top[2]), .bot1(r2_b_top[3]),
        .top_out0(c3_top1[0]), .top_out1(c3_top1[1]),
        .bot_out0(c3_top2[0]), .bot_out1(c3_top2[1])
    );

    wire signed [31:0] c3_bot1 [0:1];
    wire signed [31:0] c3_bot2 [0:1];
    block2 #(.coeff(C_3PI8)) b_l3_bot (
        .top0(r2_b_bot[0]), .top1(r2_b_bot[1]),
        .bot0(r2_b_bot[2]), .bot1(r2_b_bot[3]),
        .top_out0(c3_bot1[0]), .top_out1(c3_bot1[1]),
        .bot_out0(c3_bot2[0]), .bot_out1(c3_bot2[1])
    );

    // Pipeline register r3
    reg signed [31:0] r3_dct2_2 [0:1];
    reg signed [31:0] r3_dct4_2 [0:1];
    reg signed [31:0] r3_d44_top [0:1];
    reg signed [31:0] r3_d44_bot [0:1];
    reg signed [31:0] r3_top1 [0:1];
    reg signed [31:0] r3_top2 [0:1];
    reg signed [31:0] r3_bot1 [0:1];
    reg signed [31:0] r3_bot2 [0:1];
    always @(posedge clk) begin
        for (i = 0; i < 2; i = i + 1) begin
            r3_dct2_2[i] <= c3_dct2_2[i];
            r3_dct4_2[i] <= c3_dct4_2[i];
            r3_d44_top[i] <= c3_d44_top[i];
            r3_d44_bot[i] <= c3_d44_bot[i];
            r3_top1[i] <= c3_top1[i];
            r3_top2[i] <= c3_top2[i];
            r3_bot1[i] <= c3_bot1[i];
            r3_bot2[i] <= c3_bot2[i];
        end
    end

    // Stage 4 -> Final
    wire signed [31:0] c4_out0  = r3_dct2_2[0] + r3_dct2_2[1];
    wire signed [31:0] c4_out8  = r3_dct2_2[0] - r3_dct2_2[1];
    
    wire signed [31:0] c4_out4, c4_out12;
    block1 #(.coeff(C_PI4)) b4_out4_12 (.top(r3_dct4_2[0]), .bot(r3_dct4_2[1]), .top_out(c4_out4), .bot_out(c4_out12));

    wire signed [31:0] c4_out2, c4_out6;
    block1 #(.coeff(C_PI8)) b4_out2_6 (.top(r3_d44_top[0]), .bot(r3_d44_top[1]), .top_out(c4_out2), .bot_out(c4_out6));

    wire signed [31:0] c4_out10, c4_out14;
    block1 #(.coeff(C_3PI8)) b4_out10_14 (.top(r3_d44_bot[0]), .bot(r3_d44_bot[1]), .top_out(c4_out10), .bot_out(c4_out14));

    wire signed [31:0] c4_out1, c4_out3;
    block1 #(.coeff(C_PI16)) b4_out1_3 (.top(r3_top1[0]), .bot(r3_top1[1]), .top_out(c4_out1), .bot_out(c4_out3));

    wire signed [31:0] c4_out5, c4_out7;
    block1 #(.coeff(C_7PI16)) b4_out5_7 (.top(r3_top2[0]), .bot(r3_top2[1]), .top_out(c4_out5), .bot_out(c4_out7));

    wire signed [31:0] c4_out9, c4_out11;
    block1 #(.coeff(C_3PI16)) b4_out9_11 (.top(r3_bot1[0]), .bot(r3_bot1[1]), .top_out(c4_out9), .bot_out(c4_out11));

    wire signed [31:0] c4_out13, c4_out15;
    block1 #(.coeff(C_5PI16)) b4_out13_15 (.top(r3_bot2[0]), .bot(r3_bot2[1]), .top_out(c4_out13), .bot_out(c4_out15));

    // Pipeline register r4 (outputs)
    reg signed [31:0] out_reg [0:15];
    always @(posedge clk) begin
        out_reg[0]  <= c4_out0;   out_reg[1]  <= c4_out1;
        out_reg[2]  <= c4_out2;   out_reg[3]  <= c4_out3;
        out_reg[4]  <= c4_out4;   out_reg[5]  <= c4_out5;
        out_reg[6]  <= c4_out6;   out_reg[7]  <= c4_out7;
        out_reg[8]  <= c4_out8;   out_reg[9]  <= c4_out9;
        out_reg[10] <= c4_out10;  out_reg[11] <= c4_out11;
        out_reg[12] <= c4_out12;  out_reg[13] <= c4_out13;
        out_reg[14] <= c4_out14;  out_reg[15] <= c4_out15;
    end
    
    assign out0=out_reg[0];   assign out1=out_reg[1];   assign out2=out_reg[2];   assign out3=out_reg[3];
    assign out4=out_reg[4];   assign out5=out_reg[5];   assign out6=out_reg[6];   assign out7=out_reg[7];
    assign out8=out_reg[8];   assign out9=out_reg[9];   assign out10=out_reg[10]; assign out11=out_reg[11];
    assign out12=out_reg[12]; assign out13=out_reg[13]; assign out14=out_reg[14]; assign out15=out_reg[15];

    
    
endmodule