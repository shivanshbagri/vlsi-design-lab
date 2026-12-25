TOPS = rv32_sensor field_queue
YOSYS ?= yosys
.PHONY: all test lint synth clean $(TOPS)
all: test
test: $(TOPS)
$(TOPS):
	@mkdir -p build
	iverilog -g2012 -s tb_$@ -o build/$@ rtl/$@.sv sim/tb_$@.sv
	vvp build/$@ $(TRACE)
lint:
	@set -e; for t in $(TOPS); do verilator --lint-only -Wall rtl/$$t.sv; done
synth:
	@mkdir -p build
	@set -e; for t in $(TOPS); do $(YOSYS) -p "read_verilog -sv rtl/$$t.sv; synth -top $$t; check -assert; stat" > build/$$t.log; tail -n 24 build/$$t.log; done
clean:
	rm -rf build
