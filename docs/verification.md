# Verification notes

## RV32 sensor core

[RTL](../rtl/rv32_sensor.sv) · [Self-checking testbench with annotated machine words](../sim/tb_rv32_sensor.sv) · [RISC-V reference](https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html)

The core supports LUI, ADDI, SRLI, ADD, SUB, SLT, XOR, OR, AND, LW, SW, BEQ and BNE. EBREAK is a local simulation stop convention. The design implements a subset of RV32I. It has no interrupt handling, privileged state, cache, pipeline or memory wait states.

The instruction and data inputs require combinational reads. Byte addresses must be word aligned. Reset is synchronous and clears all registers. An unsupported encoding or a misaligned access sets a sticky fault and halts the core without committing a register write or memory request. Reset restarts at address zero.

The example program makes four trips through the load loop. A second test checks signed comparison, bit operations, LUI, an attempted write to x0 and a taken branch. Four directed fault tests check an invalid instruction, a misaligned load, a misaligned store and a misaligned taken branch.

## Field queue

[RTL](../rtl/field_queue.sv) · [Reference model and stimulus](../sim/tb_field_queue.sv)

A transfer occurs on a rising clock edge when both ready and valid are high. Both endpoints share a clock. The producer holds its sample during backpressure. Four unsigned 12-bit inputs sum to at most 16,380, which fits in 14 bits. Dropping the low two bits computes the floor of the average.

The test fills the queue with full-scale values, stalls the producer, exercises simultaneous dequeue and enqueue, then resets with data pending. A deterministic sequence varies the handshakes for 4,096 more cycles before draining the queue. A separate integer model checks order, the valid signal, backpressure and the output value on every valid cycle.

| Observation | Result |
| --- | ---: |
| Means transferred | 768 |
| Cycles with a blocked producer | 17 |
| Simultaneous full-queue exchanges | 9 |
| Scoreboard mismatches | 0 |

For a waveform, run `make test TRACE=+trace` and open `build/field.vcd` or `build/rv32.vcd` in GTKWave. The waveform in the main README uses the simulated signals from 180 to 280 ns.

## Tool results

Both top modules passed Icarus Verilog 12.0 simulation and Verilator 5.054 lint with `-Wall`. Generic synthesis used Yosys 0.72 via `make synth YOSYS=yowasp-yosys`. The final structural check found zero problems in both designs.

| Top module | Generic cells |
| --- | ---: |
| rv32_sensor | 6,076 |
| field_queue | 246 |

Cell counts depend on tool version and mapping. These figures do not estimate FPGA LUT usage, silicon area, power or achievable clock frequency.
