`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/21/2026 08:58:11 AM
// Design Name: 
// Module Name: block1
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


module block1 #(parameter signed [15:0] coeff = 16'sd362)(
    input signed [31:0] top,
    input signed [31:0] bot,
    output signed [31:0] top_out,
    output signed [31:0] bot_out
    );
    
    wire signed [31:0] top_sub;
    wire signed [47:0] mult;
    wire signed [31:0] bot_mult;
    
    assign top_sub = top - bot;
    assign mult = bot * coeff;
    assign bot_mult = mult[39:8];
    
    assign top_out = top_sub + bot_mult;
    assign bot_out = top_sub - bot_mult;
endmodule
