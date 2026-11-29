`timescale 1ns/1ps

module tb_event_queue;
    // Inputs to the event_queue module
    reg clk;
    reg rst_n;
    reg [14:0] due_vector;
    reg event_accept;
    // Outputs from the event_queue module
    wire event_valid;
    wire[3:0] event_slot;
    wire queue_empty;
    wire queue_full;
    wire queue_overflow;

    event_queue #(
        .QUEUE_DEPTH(15)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .due_vector(due_vector),
        .event_accept(event_accept),
        .event_valid(event_valid),
        .event_slot(event_slot),
        .queue_empty(queue_empty),
        .queue_full(queue_full),
        .queue_overflow(queue_overflow)
    );
    // Clock generation
    initial begin
        clk = 0;
    end
    always #5 clk = ~clk;
    // Initialise inputs and apply reset 
    initial begin
        rst_n = 0;
        due_vector = 15'b0;
        event_accept = 0;

        #20;
        rst_n = 1;

        #1;
        if (queue_empty == 1 && event_valid == 0) begin
            $display("TEST PASSED: FIFO is empty after reset");

        end
        else begin
            $display("TEST FAILED: FIFO is not empty after reset");
        end
        // TEST 2: Enqueue one medication event
        #9;
        due_vector = 15'b000000000001000;

        #10;
        due_vector = 15'b0;
        #1;
        if (event_valid == 1 && event_slot == 3 && queue_empty == 0) begin
            $display("TEST PASSED: Single event enqueued correctly");

        end
        else begin
            $display("TEST FAILED: Single event enqueue failed");
        end
        // TEST 3: Enqueue multiple simultaneous events
        #9;
        due_vector = 15'b000000000010101;

        #10;
        due_vector = 15'b0;

        #1;
        if (event_valid == 1 && event_slot == 3 && queue_empty == 0) begin
            $display("TEST PASSED: Multiple event enqueued correctly");

        end
        else begin
            $display("TEST FAILED: Multiple event enqueue failed");
        end
        // Dequeue the existing head event (slot 3)
        #3;
        event_accept = 1;

        #10;
        event_accept = 0;
        #2;

        if (event_slot == 0 && event_valid == 1) begin
            $display("TEST PASSED: Slot 0 is next");
        end
        else begin
            $display("TEST FAILED: Expected slot 0");
        end
        // TEST 4: Accept slot 0 and check that slot 2 is next
        #3;
        event_accept = 1;
        #10;
        event_accept = 0;
        #1;

        if (event_slot == 2 && event_valid == 1) begin
            $display("TEST PASSED: Slot 2 is next");
        end else begin
            $display("TEST FAILED: Expected slot 2");
        end

        // TEST 5: Accept slot 2 and check that slot 4 is next
        #4;
        event_accept = 1;
        #10;
        event_accept = 0;
        #1;

        if (event_slot == 4 && event_valid == 1) begin
            $display("TEST PASSED: Slot 4 is next");
        end else begin
            $display("TEST FAILED: Expected slot 4");
        end

        // TEST 6: Accept slot 4 and check that FIFO is empty
        #4;
        event_accept = 1;
        #10;
        event_accept = 0;
        #1;

        if (queue_empty == 1 && event_valid == 0) begin
            $display("TEST PASSED: FIFO is empty after all events are accepted");
        end else begin
            $display("TEST FAILED: FIFO should be empty");
        end
        // TEST 7: Enqueue slot 5
        #3;
        due_vector = 15'b000000000100000;
        #10;
        due_vector = 15'b0;
        #2;

        if (event_valid == 1 && event_slot == 5) begin
            $display("TEST PASSED: Slot 5 enqueued");
        end else begin
            $display("TEST FAILED: Slot 5 enqueue failed");
        end

        // TEST 8: Simultaneously dequeue slot 5 and enqueue slot 8
        #3;
        event_accept = 1;
        due_vector = 15'b000000100000000;
        #10;
        event_accept = 0;
        due_vector = 15'b0;
        #2;

        if (event_valid == 1 && event_slot == 8) begin
            $display("TEST PASSED: Simultaneous enqueue and dequeue");
        end else begin
            $display("TEST FAILED: Simultaneous enqueue and dequeue");
        end
        // TEST 9: Fill the remaining FIFO positions
        #2;
        due_vector = 15'b111111111111111;
        #10;
        due_vector = 15'b0;
        #1;

        if (queue_full == 1 && event_valid == 1 && event_slot == 8) begin
            $display("TEST PASSED: FIFO reached full capacity");
        end else begin
            $display("TEST FAILED: FIFO did not reach full capacity");
        end

        // TEST 10: Check that overflow is detected
        if (queue_overflow == 1) begin
            $display("TEST PASSED: FIFO overflow detected");
        end else begin
            $display("TEST FAILED: FIFO overflow not detected");
        end

        // TEST 11: Check that overflow signal clears
        #9;

        if (queue_overflow == 0 && queue_full == 1) begin
            $display("TEST PASSED: Overflow cleared while FIFO remains full");
        end else begin
            $display("TEST FAILED: Overflow signal did not clear correctly");
        end
        $finish;
    end
    

endmodule

