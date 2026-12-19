module top (
    input  wire       clk         ,
    input  wire       i_valid     ,
    input  wire       i_rst       ,
    input  wire       i_btn       ,
    input  wire [3:0] i_sw        ,
    input  wire       i_corrupt   ,
    output wire       o_led       
);
    wire [7:0] seed                ;
    wire [7:0] LFSR_connect_checker;
    wire [7:0] corrupt_LFSR        ;


    assign seed = {{4{1'b0}},i_sw} ;
    
    // LFSR_generator module instance
    LFSR_generator uut_generator
    (
        .clk         (clk                 ),
        .i_valid     (i_valid             ),
        .i_rst       (i_rst               ),
        .i_soft_reset(i_btn               ),
        .i_seed      (seed                ),
        .o_LFSR      (LFSR_connect_checker)
    );

    // LFSR_Checker module instance
    LFSR_Checker uut_checker
    (
        .clk         (clk                 ),
        .i_valid     (i_valid             ),
        .i_LFSR      (corrupt_LFSR        ),
        .i_rst       (i_rst               ),
        .o_lock      (o_led               )
    );

    // When i_corrupt is 1, the sequence is corrupted and the checker fails
    assign corrupt_LFSR = i_corrupt ? {LFSR_connect_checker [7:1], ~LFSR_connect_checker[0]} : LFSR_connect_checker;
    
endmodule