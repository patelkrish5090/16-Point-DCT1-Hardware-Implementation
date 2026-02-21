`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/21/2026 08:58:11 AM
// Design Name: 
// Module Name: block2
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


module block2 #(parameter signed [15:0] coeff = 16'sd362)(
    input signed [31:0] top0, top1,
    input signed [31:0] bot0, bot1,
    output signed [31:0] top_out0, top_out1,
    output signed [31:0] bot_out0, bot_out1
    );
    
    wire signed [31:0] top_sub0, top_sub1;
    wire signed [47:0] mult0, mult1;
    wire signed [31:0] bot_mult0, bot_mult1;
    
    assign top_sub0 = top0 - bot1;
    assign top_sub1 = top1 - bot0;
    
    assign mult0 = bot0 * coeff;
    assign mult1 = bot1 * coeff;
    
    assign bot_mult0 = mult0[39:8];
    assign bot_mult1 = mult1[39:8];
    
    assign top_out0 = top_sub0 + bot_mult0;
    assign top_out1 = top_sub1 + bot_mult1;
    
    assign bot_out0 = top_sub0 - bot_mult0;
    assign bot_out1 = top_sub1 - bot_mult1;
endmodule
