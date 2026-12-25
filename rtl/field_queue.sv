`default_nettype none
// Average four accepted samples per packet and queue up to four results.
// A downstream reader may stall. Hold valid and sample steady until ready.
module field_queue (
    input wire clk, reset,
    input wire [11:0] sample,
    input wire sample_valid,
    output wire sample_ready,
    output wire [11:0] mean,
    output wire mean_valid,
    input wire mean_ready
);
    reg [11:0] fifo [0:3];
    reg [1:0] head, tail, phase;
    reg [2:0] used;
    reg [13:0] sum;
    wire [13:0] total = sum + {2'b0, sample};
    assign mean_valid = !reset && used != 0;
    assign mean = mean_valid ? fifo[head] : 12'b0;
    wire pop = mean_ready && mean_valid;
    // Three partial samples can still be accepted when the queue is full.
    assign sample_ready = !reset && (phase != 3 || used < 4 || pop);
    wire take = sample_valid && sample_ready;
    wire push = take && phase == 3;
    always @(posedge clk) begin
        if (reset) begin
            head <= 0; tail <= 0; phase <= 0; used <= 0; sum <= 0;
        end else begin
            if (take) begin
                phase <= phase + 1'b1;
                sum <= push ? 14'd0 : total;
            end
            if (push) begin
                fifo[tail] <= total[13:2];
                tail <= tail + 1'b1;
            end
            if (pop) head <= head + 1'b1;
            case ({push,pop})
                2'b10: used <= used + 1'b1;
                2'b01: used <= used - 1'b1;
                default: used <= used;
            endcase
        end
    end
endmodule
`default_nettype wire
