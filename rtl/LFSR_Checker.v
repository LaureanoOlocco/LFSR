
module LFSR_Checker (
    input  wire clk                                         , // Clock signal
    input  wire i_valid                                     , // Valid signal from the LFSR generator
    input  wire [7:0] i_LFSR                                , // LFSR value from the generator
    input  wire i_rst                                       , // Asynchronous reset
    output wire o_lock                                        // Output signal indicating whether the checker is locked  
        
);

    // Counter register declarations

    // Register initialization
    reg [2:0] valid_counter                                         ;  // Counter for valid values (up to 5)
    reg [2:0] invalid_counter                                       ;  // Counter for invalid values (up to 3)
    reg [7:0] LFSR                                                  ;
    wire feedback = LFSR[7] ^ (LFSR[6:0]==7'b0000000)               ; //i_LFSR[7]
    //wire feedback = LFSR[7] ^ i_LFSR[7]                             ;
    reg aux_lock                                                    ;
    reg [7:0] bufferLFSR                                            ;
    

    // Sequential logic for the counters and the lock state
    always @(posedge clk or posedge i_rst) begin

        if (i_rst) begin
            // Asynchronous reset: clears all counters and unlocks
            valid_counter   <= 3'b000           ;
            invalid_counter <= 3'b000           ;  
            aux_lock        <= 1'b0             ; // starts unlocked
            LFSR            <= 8'b00000001      ;
            bufferLFSR      <= 8'd0             ;
        end 
        
        else  begin
            
            if (i_valid) begin

               bufferLFSR <= i_LFSR;

                if ((aux_lock == 1'd0) && (bufferLFSR != LFSR) ) begin

                    LFSR <= i_LFSR                  ;
                    
                end

                else begin
                    

                    LFSR[0] <= feedback             ;
                    LFSR[1] <= LFSR[0] ^ feedback   ;
                    LFSR[2] <= LFSR[1]              ;
                    LFSR[3] <= LFSR[2]              ;
                    LFSR[4] <= LFSR[3]              ;
                    LFSR[5] <= LFSR[4] ^ feedback   ;
                    LFSR[6] <= LFSR[5] ^ feedback   ;
                    LFSR[7] <= LFSR[6]              ;
                    
                end

                if(bufferLFSR == LFSR) begin //valid

                    valid_counter <= valid_counter + 1              ;
                    invalid_counter <= 0                            ;
                    if(valid_counter>= 5) begin
                        aux_lock <= 1'd1                            ;
                        valid_counter <= 3'd0                       ;
                    end
                end
                // while unlocked, an invalid value causes the checker to reload its LFSR from i_LFSR
                else if (bufferLFSR != LFSR) begin //invalid

                        invalid_counter <= invalid_counter + 1'd1       ;
                        valid_counter <= 3'd0                           ;
                        if(invalid_counter>=3'd3) begin
                            aux_lock<= 1'd0                             ;
                            invalid_counter <= 3'd0                     ;

                        end
                end
            end
        end
    end    

assign o_lock = aux_lock                                                ;
  
endmodule
