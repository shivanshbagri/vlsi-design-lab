`default_nettype none
// Single-cycle teaching core. Instruction and data reads are combinational.
// Reset is synchronous. A halted core stays halted until the next reset.
module rv32_sensor (
    input wire clk, reset,
    output reg [31:0] pc,
    input wire [31:0] insn, read_data,
    output reg [31:0] address,
    output wire [31:0] write_data,
    output wire store, load,
    output reg halted, fault
);
    reg [31:0] regs [0:31];
    wire [4:0] rd = insn[11:7];
    wire [4:0] rs1 = insn[19:15], rs2 = insn[24:20];
    wire [31:0] a = rs1==0 ? 0 : regs[rs1];
    wire [31:0] b = rs2==0 ? 0 : regs[rs2];
    wire [31:0] imm_i = {{20{insn[31]}}, insn[31:20]};
    wire [31:0] imm_s = {{20{insn[31]}}, insn[31:25], insn[11:7]};
    wire [31:0] imm_b = {{19{insn[31]}}, insn[31], insn[7],
                          insn[30:25], insn[11:8], 1'b0};
    reg [31:0] result, pc_next;
    reg bad, stop, wr, reading, writing;
    assign write_data = b;
    assign store = writing && !bad && !halted && !reset;
    assign load  = reading && !bad && !halted && !reset;
    always @* begin
        bad = 0; stop = 0; wr = 0; reading = 0; writing = 0;
        address = 0; result = 0; pc_next = pc + 4;
        case (insn[6:0])
            7'b0110111: begin wr = 1; result = {insn[31:12],12'b0}; end // LUI
            7'b0010011: begin
                wr = 1;
                case (insn[14:12])
                    3'b000: result = a + imm_i;
                    3'b101: begin
                        bad = insn[31:25] != 0;
                        result = a >> insn[24:20];
                    end
                    default: bad = 1;
                endcase
            end
            7'b0110011: begin
                wr = 1;
                case ({insn[31:25],insn[14:12]})
                    10'b0000000_000: result = a + b;
                    10'b0100000_000: result = a - b;
                    10'b0000000_010: result = {31'b0,$signed(a) < $signed(b)};
                    10'b0000000_100: result = a ^ b;
                    10'b0000000_110: result = a | b;
                    10'b0000000_111: result = a & b;
                    default: bad = 1;
                endcase
            end
            7'b0000011,7'b0100011: begin
                writing = insn[5]; reading = !writing; wr = reading;
                address = a + (writing ? imm_s : imm_i);
                bad = insn[14:12] != 3'b010 || address[1:0] != 0;
                result = read_data;
            end
            7'b1100011: begin
                case (insn[14:12])
                    3'b000: if (a == b) pc_next = pc + imm_b;
                    3'b001: if (a != b) pc_next = pc + imm_b;
                    default: bad = 1;
                endcase
                if (pc_next[1:0] != 0) bad = 1;
            end
            7'b1110011: begin stop = insn == 32'h00100073; bad = !stop; end
            default: bad = 1;
        endcase
    end
    integer i;
    always @(posedge clk) begin
        if (reset) begin
            pc <= 0; fault <= 0; halted <= 0;
            for (i=0; i<32; i=i+1) regs[i] <= 0;
        end else if (!halted) begin
            if (bad || stop) begin
                fault <= bad;
                halted <= 1;
            end else begin
                if (wr && rd != 0) regs[rd] <= result;
                pc <= pc_next;
            end
        end
    end
endmodule
`default_nettype wire
