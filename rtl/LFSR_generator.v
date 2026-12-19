/* 

An n-bit LFSR can generate a sequence of 2^(n-1) states before repeating

Galois combinations: 2-3/4/5/6/7

Fibonacci combinations: 1-6-7, 1-5-6


*/
module LFSR_generator 
(
    input  wire clk                      ,
    input  wire i_valid                  ,
    input  wire i_rst                    ,           // Asynchronous reset to load the fixed seed value
    input  wire i_soft_reset             ,           // Synchronous reset to register the value of i_seed
    input  wire [7:0] i_seed             ,           // Initial seed
    output wire [7:0] o_LFSR                        // LFSR output
    //output wire o_valid
);


reg [7:0] LFSR                                     ;
wire feedback = LFSR[7] ^ (LFSR[6:0]==7'b0000000)  ;
always @(posedge clk or posedge i_rst) 
begin
    if (i_rst)  begin
        // Asynchronous reset: load the fixed seed value
        LFSR <= 8'b11111111                        ;
    end 
    
    else if (i_soft_reset) begin
        // Synchronous reset: register the value of i_seed
        LFSR <= i_seed                             ;
    end 

    else if (i_valid) begin
        
        // Generate a new value only when i_valid is asserted
        LFSR[0] <= feedback             ;
        LFSR[1] <= LFSR[0] ^ feedback   ;
        LFSR[2] <= LFSR[1]              ;
        LFSR[3] <= LFSR[2]              ;
        LFSR[4] <= LFSR[3]              ;
        LFSR[5] <= LFSR[4] ^ feedback   ;
        LFSR[6] <= LFSR[5] ^ feedback   ;
        LFSR[7] <= LFSR[6]              ;
        
    end
end
assign o_LFSR = LFSR                    ;

endmodule
