`timescale 1ns/1ps
module tb_field_queue;
    reg clk=0, reset=1, sample_valid=0, mean_ready=0;
    reg [11:0] sample=0;
    wire [11:0] mean;
    wire sample_ready,mean_valid;
    field_queue dut(.*);
    always #5 clk=!clk;
    integer model[0:4095];
    integer r=0,w=0,sum=0,n=0,received=0,blocked=0,exchange=0,i;
    reg [31:0] pattern=32'h1a215fac;
    reg held=0;
    reg [11:0] previous=0;
    // Check outputs before each rising edge, then advance the reference model.
    always @(posedge clk) begin
        if (reset) begin
            r=0;w=0;n=0;sum=0;held=0;
            if (mean_valid || sample_ready) $fatal(1,"transfer during reset");
        end else begin
            if (mean_valid !== (r!=w)) $fatal(1,"wrong valid");
            if (sample_ready !== ((w-r<4) || n<3 || mean_ready))
                $fatal(1,"wrong backpressure");
            if (held && (!sample_valid || previous!==sample)) $fatal(1,"test source dropped sample");
            held=sample_valid && !sample_ready; previous=sample;
            if (held) blocked=blocked+1;
            if (mean_valid && mean !== model[r][11:0]) $fatal(1,"data mismatch at %0d",r);
            if (mean_valid && mean_ready) begin
                if (w-r==4 && n==3 && sample_valid) exchange=exchange+1;
                r=r+1;received=received+1;
            end
            if (sample_valid && sample_ready) begin
                sum=sum+sample;n=n+1;
                if (n==4) begin model[w]=sum/4;w=w+1;n=0;sum=0;end
            end
            if (w-r>4 || w<r) $fatal(1,"bad occupancy");
        end
    end
    initial begin
        if ($test$plusargs("trace")) begin
            $dumpfile("build/field.vcd");$dumpvars(0,tb_field_queue);
        end
        @(negedge clk);reset=0;sample_valid=1;sample=4095;
        repeat(25) @(negedge clk); // FIFO full with three partial samples
        mean_ready=1;
        repeat(2) @(negedge clk);
        reset=1; @(negedge clk);reset=0;
        for(i=0;i<4096;i=i+1) begin
            pattern={pattern[30:0],pattern[31]^pattern[21]^pattern[1]^pattern[0]};
            mean_ready=pattern[2] && pattern[9];
            if (!held) begin sample_valid=pattern[1] || pattern[6];sample=pattern[23:12]; end
            @(negedge clk);
        end
        mean_ready=1;
        if (held) @(negedge clk);
        while(n!=0) begin sample_valid=1;sample=0;@(negedge clk);end
        sample_valid=0;repeat(6) @(negedge clk);
        if (w!=r || mean_valid || blocked==0 || exchange==0 || received<500)
            $fatal(1,"missing coverage or drain failure");
        $display("PASS means=%0d stalled_cycles=%0d full_exchanges=%0d",received,blocked,exchange);
        $finish;
    end
endmodule
