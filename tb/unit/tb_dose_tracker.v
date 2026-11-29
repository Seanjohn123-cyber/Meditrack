`timescale 1ns/1ps

module tb_dose_tracker;
    // Inputs
    reg clk;
    reg rst_n;
    reg reminder_start_pulse;
    reg ack_event_pulse;
    reg missed_event_pulse;

    //outputs
    wire [7:0] start_count;
    wire [7:0] ack_count;
    wire [7:0] missed_count;

    // Instantiate the DUT
    dose_tracker dut (
        .clk(clk),
        .rst_n(rst_n),
        .reminder_start_pulse(reminder_start_pulse),
        .ack_count(ack_count),
        .missed_event_pulse(missed_event_pulse),
        .start_count(start_count),
        .missed_count(missed_count),
        .ack_event_pulse(ack_event_pulse)

    );
    
    //clock generated
    initial begin
        clk = 0;
    end

    always #5 clk = ~clk;

    initial begin
        // Initialise inputs
        rst_n = 0;
        reminder_start_pulse = 0;
        ack_event_pulse = 0;
        missed_event_pulse = 0;

        // Hold reset for 20ns
        #20;
        rst_n = 1;

        #1;
        if (start_count == 0 && missed_count == 0 && ack_count == 0) begin
            $display("TEST PASSED: All counters reset to zero");

        end
        else begin
            $display("TEST FAILED: counters did not reset");
        end

        // TEST 2: Reminder start pulse
        #3;
        reminder_start_pulse = 1;
        #10;
        reminder_start_pulse = 0;
        #1;

        if (start_count == 1) begin
            $display("TEST PASSED: Start counter incremented");
        end
         else begin
            $display("TEST FAILED: Start counter incorrect");
        end

        // TEST 3: Acknowledgement pulse
        #4;
        ack_event_pulse = 1;
        #10;
        ack_event_pulse = 0;
        #1;

        if (ack_count == 1) begin
            $display("TEST PASSED: ACK counter incremented");
        end else begin
            $display("TEST FAILED: ACK counter incorrect");
        end

        // TEST 4: Missed event pulse
        #4;
        missed_event_pulse = 1;
        #10;
        missed_event_pulse = 0;
        
        #1;
        if (missed_count == 1) begin
            $display("TEST PASSED: Missed counter incremented");
        end 
        else begin
            $display("TEST FAILED: Missed counter incorrect");
        end
        
        // TEST 5: Idle behaviour
        #30;
        if (start_count == 1 && ack_count == 1 && missed_count == 1) begin
            $display("TEST PASSED: Counters remain unchanged during idle");
        end 
        else begin
            $display("TEST FAILED: Counters changed during idle");
        end

        // TEST 6: Simultaneous pulses
        @(negedge clk);
        reminder_start_pulse = 1;
        ack_event_pulse = 1;
        missed_event_pulse = 1;

        @(negedge clk);
        reminder_start_pulse = 0;
        ack_event_pulse = 0;
        missed_event_pulse = 0;

        #1;
        if (start_count == 2 && ack_count == 2 && missed_count == 2) begin
            $display("TEST PASSED: All counters incremented simultaneously");
        end 
        else begin
            $display("TEST FAILED: Simultaneous pulse test failed");
        end

        // TEST 7: Saturation at 255
        repeat (253) begin
            @(negedge clk);
            reminder_start_pulse = 1;
            ack_event_pulse = 1;
            missed_event_pulse = 1;

            @(negedge clk);
            reminder_start_pulse = 0;
            ack_event_pulse = 0;
            missed_event_pulse = 0;
        end

        #1;
        if (start_count == 255 && ack_count == 255 && missed_count == 255) begin
            $display("TEST PASSED: All counters reached 255");
        end 
        else begin
            $display("TEST FAILED: Counters did not reach 255");
        end

        // TEST 8: Counters remain at 255
        @(negedge clk);
        reminder_start_pulse = 1;
        ack_event_pulse = 1;
        missed_event_pulse = 1;

        @(negedge clk);
        reminder_start_pulse = 0;
        ack_event_pulse = 0;
        missed_event_pulse = 0;

        #1;
        if (start_count == 255 && ack_count == 255 && missed_count == 255) begin
            $display("TEST PASSED: Counters remain saturated at 255");
        end 
        else begin
            $display("TEST FAILED: Counter overflow occurred");
        end

        // TEST 9: Asynchronous reset
        @(negedge clk);
        rst_n = 0;

        #1;
        if (start_count == 0 && ack_count == 0 && missed_count == 0) begin
            $display("TEST PASSED: Asynchronous reset cleared all counters");
        end 
        else begin
            $display("TEST FAILED: Asynchronous reset failed");
        end

        $finish;
    end

endmodule

