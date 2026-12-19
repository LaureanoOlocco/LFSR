`timescale 1ns/1ps

// The testbench has no inputs or outputs because it is a test environment that drives its signals internally.

module tb_LFSR_generator;

    // Testbench signals
    reg     clk                                                                                 ;
    reg     i_valid                                                                             ;
    reg     i_rst                                                                               ;
    reg     i_soft_reset                                                                        ;
    reg     [7:0] i_seed                                                                        ;
    wire    [7:0] o_LFSR                                                                        ;   
    reg     [7:0] seed_reg                                                                      ;
    
   // Checker signals
    wire    o_lock                                                                              ;
  
// LFSR_generator module instance
LFSR_generator uut_generator 
(
    .clk(clk)                                                                                   ,
    .i_valid(i_valid)                                                                           ,
    .i_rst(i_rst)                                                                               ,
    .i_soft_reset(i_soft_reset)                                                                 ,
    .i_seed(i_seed)                                                                             ,
    .o_LFSR(o_LFSR)
);


// LFSR_Checker module instance
LFSR_Checker uut_checker
(
    .clk(clk)                                                                                   ,
    .i_valid(i_valid)                                                                           ,
    .i_LFSR(o_LFSR)                                                                             ,
    .i_rst(i_rst)                                                                               ,
    .o_lock(o_lock)
);

// 100 MHz clock
always #5 clk=~clk                                                                              ;

//! Task to change the value of i_seed
task change_seed(input [7:0] new_seed)                                                          ;
    begin
        i_seed = new_seed                                                                       ;
    end
endtask

// Task to assert the asynchronous reset (i_rst)
task async_reset                                                                                ;   
    reg [7:0] random_reset_async;                           
    begin
        random_reset_async = $urandom_range(1,2000);
        @(posedge clk) i_rst = 1                                                                ;
        # random_reset_async                                                                    ;           // random delay between 1 us and 250 us
        @(posedge clk) i_rst = 0                                                                ;
    end
endtask

// Task to assert the synchronous reset (i_soft_reset)
task sync_reset                                                                                 ;
    reg [7:0] random_reset; 
    begin
        random_reset = $urandom_range (1,2000);
        @(posedge clk) i_soft_reset = 1                                                         ;
        # random_reset                                                                          ; // random delay between 1 us and 250 us
        @(posedge clk) i_soft_reset = 0                                                         ;
    end
endtask


task test_periodicity_init_value;
    integer cycle_count;
    reg [7:0] previous_value;
    
    
    begin
        // Initialize the cycle counter
        cycle_count = 0                                                                                        ;
        i_valid     = 0                                                                                        ; 
        // previous_value = o_LFSR                                                                                ;
        @(posedge clk)                                                                                         ;
        previous_value = o_LFSR                                                                                ;
        // Run the test for 256 cycles
        repeat (256) 
        begin
            
            i_valid=1                               ;  // assert valid (so that a new LFSR value is generated)
            @(posedge clk)                          ;
            cycle_count = cycle_count + 1           ;
            

            // Check whether the LFSR value repeats
            if (o_LFSR == previous_value) begin
                $display("Seed: %b.", i_seed)                                                                  ;
                $display("Periodicity test passed with initial value from o_LFSR after %d cycles", cycle_count);
                $display("Init_value: %b", previous_value)                                                     ;
                $display("current_value: %b", o_LFSR)                                                          ; 
            end
        end

        i_valid=0                                                                                              ;
        
        
    end
endtask



task test_periodicity_random_seeds;
    integer cycle_count;
    reg [7:0] previous_value;
    reg [7:0] random_seed;
    integer seed_counter;

    begin
        // Initialize the cycle counter and the seed counter
        cycle_count  = 0;
        seed_counter = 0;

        // Run the test with several random seeds
        repeat (10) begin // Replace 10 with the number of seeds to test
            // Generate a random seed
            random_seed = $urandom_range(1, 255)                                                               ; // Generate a random value between 1 and 255
            $display("Testing with random seed: %b", random_seed)                                              ;

            // Load the random seed into the LFSR
            change_seed(random_seed)                                                                           ;

            // Capture the initial value of the LFSR output
            @(posedge clk)                                                                                     ;
            previous_value = o_LFSR                                                                            ;

            // Initialize the cycle counter
            cycle_count = 0                                                                                    ;

            // Run the test for 256 cycles for each seed
            repeat (256) begin
                i_valid=1                                                                                      ;
                @(posedge clk)                                                                                 ;
                cycle_count = cycle_count + 1                                                                  ;

                // Check whether the LFSR value repeats
                if (o_LFSR == previous_value) begin
                    $display("Periodicity found with random seed %b after %d cycles", random_seed, cycle_count);
                    // Exit the loop if periodicity is found
                    
                end
            end

            // Report if no periodicity was found for the current seed
            if (o_LFSR != previous_value) begin
                $display("No periodicity found with random seed %b within 256 cycles", random_seed);
            end

            // Increment the tested-seed counter
            seed_counter = seed_counter + 1                                                     ;
        end

        // End the test after all seeds have been tested
        $display("Random seed periodicity test completed after testing %d seeds.", seed_counter);
        
    end
endtask

// Signal monitoring throughout the simulation
initial begin
    $monitor("Time: %0d, o_lock: %b, valid_counter: %d, invalid_counter: %d", $time, o_lock, uut_checker.valid_counter, uut_checker.invalid_counter);
end

// Main test process
initial begin 
    // Signal initialization
    
    $display("Enters initial cycle")                                                            ;
    clk             = 0                                                                         ;
    i_valid         = 0                                                                         ;
    i_rst           = 0                                                                         ;  
    i_soft_reset    = 0                                                                         ;
    i_seed          = 8'b11111111                                                               ; // Initial seed value
    seed_reg        = 8'b00000000                                                               ; 
   

    // Perform an asynchronous reset at startup
    //async_reset                                                                                 ;  
    //@(posedge clk) i_valid = 1                                                                      ;
    //sync_reset    
                                                                                                ;
    // Generate a random valid signal and run tests
    // repeat(255) begin
    //     @(posedge clk)                                                                          ; // Generate a valid signal whose value randomly changes or not on each clock cycle.
    //     i_valid = $random % 2                                                                   ; // Randomly toggles between 0 and 1
    //     #100                                                                                    ;
    //     if (i_valid) begin
    //         seed_reg = o_LFSR                                                                   ; // Store the LFSR value
    //         change_seed(seed_reg)                                                               ; // Change the seed randomly
    //         sync_reset                                                                          ; // Perform a synchronous reset
    //     end
    // end
    #10        ;    
    i_rst   = 1;
    #10        ;    
    i_rst   = 0;    
    #10        ;                                                                                      
    i_valid = 1; 
    #2560      ;                                                                                          
    

    // Run the periodicity tests
    //test_periodicity_init_value                                                                 ; // Test with a specific fixed seed
    //test_periodicity_random_seeds                                                               ; // Call the task that tests periodicity with random seeds
    
    // End the simulation
    $finish                                                                                     ;        
end


endmodule