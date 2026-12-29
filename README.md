# VLSI Design Lab · Shivansh Bagri

[![RTL verification](https://github.com/shivanshbagri/vlsi-design-lab/actions/workflows/rtl.yml/badge.svg)](https://github.com/shivanshbagri/vlsi-design-lab/actions/workflows/rtl.yml)

Two small SystemVerilog designs explore the same question. How do you turn a stream of sensor readings into a reliable summary when the reader can stall?

[Processor](rtl/rv32_sensor.sv) · [Averaging FIFO](rtl/field_queue.sv) · [Verification notes](docs/verification.md) · [Academic projects](docs/projects.md) · [GitHub profile](https://github.com/shivanshbagri)

## Run the simulations

From the repository root, run `make test` with GNU Make and Icarus Verilog installed. No board, firmware image or cross-compiler is required. The tests use synthetic inputs.

```sh
make test                 # Both self-checking simulations
make test TRACE=+trace    # Also write VCD files to build/
make lint                 # Optional, requires Verilator
make synth                # Optional, requires Yosys
```

| Design | What to look for | Test result |
| --- | --- | --- |
| [RV32 sensor core](rtl/rv32_sensor.sv) | A short program loads four words, sums them, shifts right by two and stores the result. | 4 loads, 1 store, mean 550 |
| [Field queue](rtl/field_queue.sv) | Four 12-bit samples become one result. A four-entry FIFO absorbs stalls. | 768 results compared against a reference model |

The [verification workflow](.github/workflows/rtl.yml) runs both testbenches, Verilator lint and Yosys synthesis on Ubuntu 24.04. To reproduce the tool setup locally on Ubuntu, run

```sh
sudo apt-get update
sudo apt-get install -y make iverilog verilator yosys
make test && make lint && make synth
```

## What happens when the reader stops?

![Simulation waveform showing how the queue stalls and resumes on a simultaneous push and pop](docs/queue.svg)

Once the output queue is full, the accumulator can still accept three readings. The fourth needs a free slot. At 260 ns the reader raises `mean_ready`. At the next rising clock edge it takes the oldest mean while the circuit writes the next one into the freed slot.

## Two ways to compute a mean

The processor can change the operation by changing the program. The streaming design spends less hardware on control and accepts one sample per clock while the consumer keeps up. Both truncate the fractional part. For inputs 450, 620, 480 and 651, the sum is 2,201 and the integer result is 550.

These are educational RTL examples developed with AI assistance for this portfolio. The results cover simulation, lint and generic synthesis. FPGA placement, physical timing and field measurements remain open.

[Shivansh Bagri on LinkedIn](https://www.linkedin.com/in/shivansh-bagri-788172256/) · [Khetvaani Technologies](https://www.khetvaani.in/)
