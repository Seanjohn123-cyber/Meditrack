module event_queue #(
    parameter QUEUE_DEPTH = 15
)(
    input wire clk,
    input wire rst_n,

    input wire [14:0] due_vector, // due medications
    input wire event_accept, //tells us when to remove the current head event.

    output wire event_valid, //indicates that an event is waiting.
    output wire [3:0] event_slot, //identifies the event at the front of the queue.

    output wire queue_empty,
    output wire queue_full,
    output reg queue_overflow
);
    // FIFO storage: each entry holds a 4-bit slot ID
    reg [3:0] fifo [0:QUEUE_DEPTH-1];
    // Number of events currently stored in the FIFO
    integer count;
    // Next-state storage used to calculate FIFO updates
    reg [3:0] fifo_next[0:QUEUE_DEPTH-1];
    integer count_next;
    // Loop variables
    integer i;
    integer j;
    // Overflow flag for the next clock cycle
    reg overflow_next;

    assign event_valid = (count != 0);
    assign event_slot = (count != 0) ? fifo[0] : 4'b0000;

    assign queue_empty = (count == 0);
    assign queue_full = (count == QUEUE_DEPTH);



    // Combinational logic: calculate the next FIFO state
    always @(*) begin
        // Start by keeping the current FIFO content
        count_next = count;
        overflow_next = 1'b0;

        for (i = 0; i< QUEUE_DEPTH; i = i + 1) begin
            fifo_next[i] = fifo[i];
        end
        // STEP 1: Remove the head event if it has been accepted
        if (event_accept && (count_next > 0))begin
            for(i = 0; i < QUEUE_DEPTH-1; i = i + 1)begin
                fifo_next[i] = fifo_next[i+1];
            end

            count_next = count_next - 1;
        end
        // STEP 2: Add every slot indicated by due_vector
        for (i = 0; i < 15; i = i + 1) begin
            if(due_vector[i]) begin
                
                if(count_next < QUEUE_DEPTH) begin
                    fifo_next[count_next] = i;
                    count_next = count_next + 1;
                end
                else begin
                    overflow_next = 1'b1;
                end
            end
        end
    end
    // Sequential logic: update the actual FIFO state
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 0;
            queue_overflow <= 0;

            for (j = 0; j < QUEUE_DEPTH; j = j +1)begin
                fifo[j] <= 0;
            end
        end  
        else begin
            count <= count_next;
            queue_overflow <= overflow_next;

            for (j = 0; j < QUEUE_DEPTH; j = j +1)begin
                fifo[j] <= fifo_next[j];
            end    

        end
    end
endmodule