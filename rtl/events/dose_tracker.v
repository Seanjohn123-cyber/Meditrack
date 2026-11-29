module dose_tracker(
    input wire clk,
    input wire rst_n,

    input wire reminder_start_pulse,
    input wire ack_event_pulse,
    input wire missed_event_pulse,

    output reg [7:0] start_count,
    output reg [7:0] ack_count,
    output reg [7:0] missed_count

);
    always @(posedge clk or negedge rst_n) begin
       if (!rst_n) begin
        start_count <= 0;
        ack_count <= 0 ;
        missed_count <= 0;
       end
       else begin
        if (reminder_start_pulse && start_count < 255) begin
            start_count <= start_count + 1;
        end
        if (ack_event_pulse && ack_count < 255) begin
            ack_count <= ack_count + 1;
        end
        if (missed_event_pulse && missed_count < 255) begin
            missed_count <= missed_count + 1;
        end
       end
    end
endmodule