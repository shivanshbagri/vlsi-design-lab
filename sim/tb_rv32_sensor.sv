`timescale 1ns/1ps
module tb_rv32_sensor;
    reg clk=0, reset=1;
    always #5 clk = !clk;
    wire [31:0] pc, address, write_data;
    wire halted, fault, load, store;
    reg [31:0] rom[0:31], ram[0:31];
    wire [31:0] insn = rom[pc[6:2]];
    wire [31:0] read_data = ram[address[6:2]];
    rv32_sensor dut(.*);
    integer stores=0, loads=0, i;
    always @(posedge clk) begin
        if (load && store) $fatal(1,"conflicting memory requests");
        if ((load || store) && (address > 124 || address[1:0] != 0))
            $fatal(1,"unexpected address");
        if (load) loads <= loads+1;
        if (store) begin
            ram[address[6:2]] <= write_data;
            stores <= stores+1;
        end
    end
    task run(input expected_fault, input [31:0] expected_pc);
        integer cycles;
        begin
            reset=1; @(negedge clk); reset=0;
            for(cycles=0;cycles<80 && !halted;cycles=cycles+1) @(negedge clk);
            if (halted !== 1 || fault !== expected_fault || pc !== expected_pc)
                $fatal(1,"unexpected stop pc=%h fault=%b",pc,fault);
            repeat (2) begin
                @(negedge clk);
                if (store || load || pc !== expected_pc) $fatal(1,"unstable halt");
            end
            reset=1;
        end
    endtask
    initial begin
        if ($test$plusargs("trace")) begin
            $dumpfile("build/rv32.vcd"); $dumpvars(0,tb_rv32_sensor);
        end
        for(i=0;i<32;i=i+1) begin rom[i]=32'hffffffff; ram[i]=0; end
        // Sum four unsigned 12-bit samples. x1 is a byte pointer.
        ram[0]=450; ram[1]=620; ram[2]=480; ram[3]=651;
        rom[0]=32'h00400113;  // addi x2,x0,4
        rom[1]=32'h0000a203;  // loop: lw x4,0(x1)
        rom[2]=32'h004181b3;  // add x3,x3,x4
        rom[3]=32'h00408093;  // addi x1,x1,4
        rom[4]=32'hfff10113;  // addi x2,x2,-1
        rom[5]=32'hfe0118e3;  // bne x2,x0,loop (-16)
        rom[6]=32'h0021d293;  // srli x5,x3,2
        rom[7]=32'h0050a023;  // sw x5,0(x1)
        rom[8]=32'h00100073;  // ebreak
        run(0,32);
        if (ram[4] !== 550 || loads!=4 || stores!=1) $fatal(1,"wrong mean or bus count");
        $display("PASS mean=%0d loads=%0d stores=%0d",ram[4],loads,stores);

        rom[0]=32'hfff00093; // addi x1,x0,-1
        rom[1]=32'h00300113; // addi x2,x0,3
        rom[2]=32'h402081b3; // sub x3,x1,x2
        rom[3]=32'h0020a233; // slt x4,x1,x2
        rom[4]=32'h0020c2b3; // xor x5,x1,x2
        rom[5]=32'h0020e333; // or  x6,x1,x2
        rom[6]=32'h0020f3b3; // and x7,x1,x2
        rom[7]=32'h80000437; // lui x8,0x80000
        rom[8]=32'h00400013; // attempted write to x0
        rom[9]=32'h00000463; // beq x0,x0,+8
        rom[10]=32'hffffffff;
        rom[11]=32'h00100073;
        run(0,44);
        if (dut.regs[0] !== 0 || dut.regs[3] !== 32'hfffffffc ||
            dut.regs[4] !== 1 || dut.regs[5] !== 32'hfffffffc ||
            dut.regs[6] !== 32'hffffffff || dut.regs[7] !== 3 ||
            dut.regs[8] !== 32'h80000000) $fatal(1,"ALU mismatch");
        $display("PASS ALU, x0 and branch");
        rom[0]=32'h00000000; run(1,0); // illegal
        rom[0]=32'h00002123; run(1,0); // misaligned store
        rom[0]=32'h00202083; run(1,0); // misaligned load
        rom[0]=32'h00000163; run(1,0); // misaligned branch target
        if (stores!=1 || loads!=4) $fatal(1,"fault caused a bus request");
        $display("PASS 4 fault paths with no extra memory requests");
        $finish;
    end
endmodule
