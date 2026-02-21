`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/21/2026 08:58:11 AM
// Design Name: 
// Module Name: block3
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


module block3 #(parameter signed [15:0] coeff = 16'sd362)(
    input signed [31:0] top0, top1, top2, top3,
    input signed [31:0] bot0, bot1, bot2, bot3,
    output signed [31:0] top_out0, top_out1, top_out2, top_out3,
    output signed [31:0] bot_out0, bot_out1, bot_out2, bot_out3
    );
    
    wire signed [31:0] top_sub0, top_sub1, top_sub2, top_sub3;
    wire signed [47:0] mult0, mult1, mult2, mult3;
    wire signed [31:0] bot_mult0, bot_mult1, bot_mult2, bot_mult3;
    
    assign top_sub0 = top0 - bot3;
    assign top_sub1 = top1 - bot2;
    assign top_sub2 = top2 - bot1;
    assign top_sub3 = top3 - bot0;
    
    assign mult0 = bot0 * coeff;
    assign mult1 = bot1 * coeff;
    assign mult2 = bot2 * coeff;
    assign mult3 = bot3 * coeff;
    
    assign bot_mult0 = mult0[39:8];
    assign bot_mult1 = mult1[39:8];
    assign bot_mult2 = mult2[39:8];
    assign bot_mult3 = mult3[39:8];
    
    assign top_out0 = top_sub0 + bot_mult0;
    assign top_out1 = top_sub1 + bot_mult1;
    assign top_out2 = top_sub2 + bot_mult2;
    assign top_out3 = top_sub3 + bot_mult3;
    
    assign bot_out0 = top_sub0 - bot_mult0;
    assign bot_out1 = top_sub1 - bot_mult1;
    assign bot_out2 = top_sub2 - bot_mult2;
    assign bot_out3 = top_sub3 - bot_mult3;   
endmodule
