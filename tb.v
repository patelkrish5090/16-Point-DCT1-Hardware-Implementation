`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/21/2026 10:20:39 AM
// Design Name: 
// Module Name: tb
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


module tb(

    );
    
    reg clk, reset, start;
    reg [7:0] INPUT_A, INPUT_B;
    wire signed [20:0] OUTPUT_A, OUTPUT_B;
    wire [3:0] INDEX_A, INDEX_B;
    wire output_en;

    DCT dut (
        .clk(clk), .reset(reset), .start(start),
        .INPUT_A(INPUT_A), .INPUT_B(INPUT_B),
        .OUTPUT_A(OUTPUT_A), .OUTPUT_B(OUTPUT_B),
        .INDEX_A(INDEX_A), .INDEX_B(INDEX_B),
        .output_en(output_en)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        reset = 1; start = 0; INPUT_A = 0; INPUT_B = 0;
        #20 reset = 0;
        #10;

        start = 1; INPUT_A = 1;  INPUT_B = 2;  #10;
        start = 0; INPUT_A = 3;  INPUT_B = 4;  #10;
                   INPUT_A = 5;  INPUT_B = 6;  #10;
                   INPUT_A = 7;  INPUT_B = 8;  #10;
                   INPUT_A = 9;  INPUT_B = 16; #10;
                   INPUT_A = 17; INPUT_B = 18; #10;
                   INPUT_A = 19; INPUT_B = 18; #10;
                   INPUT_A = 21; INPUT_B = 22; #10;

        wait(output_en == 1);
        wait(output_en == 0);
        
        #20 $finish;
    end
    
    always @(posedge clk) begin
        if (output_en) begin
            $display("Time: %0t | X[%0d] = %f | X[%0d] = %f", 
                      $time, INDEX_A, $itor(OUTPUT_A)/256.0, INDEX_B, $itor(OUTPUT_B)/256.0);
        end
    end
endmodule
