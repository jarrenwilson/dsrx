SHELL := /bin/bash
# Run every command from the repo root.
# Add a block here once its test passes. CI and `make test` run exactly this list.
DONE := strobe_gen uart_tx
TESTS:= uart_tx_reset
RTL   ?= rtl
PY    ?= python3
TOP   ?= blinky
B     := build
BOARD := fpga/tangnano20k
SRCS  := $(wildcard $(RTL)/*.sv)
IV    := iverilog -g2012 -s tb -y $(RTL) -y $(BOARD) -Y .sv
DEV   := GW2AR-LV18QN88C8/I7
LINT  := verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-MULTITOP -Wno-UNUSEDSIGNAL

.PHONY: help test lint coeffs spice bit prog flash clean

help:
	@echo "make test            run every finished block"
	@echo "make test-nco        run one block"
	@echo "make wave-nco        open its waveform"
	@echo "make lint            lint finished blocks"
	@echo "make spice           ngspice front end into your RTL"
	@echo "make bit TOP=blinky  build a bitstream (TOP=dsrx_top for the receiver)"
	@echo "make prog TOP=...    load it (lost at power-off)"
	@echo "make flash TOP=...   store it in flash"

test: $(DONE:%=test-%) $(TESTS:%=test-%)

test-%:
	@mkdir -p $(B)
	@rm -f $(B)/$*_out.txt
	@$(PY) verify/dv.py stim $*
	@$(IV) -o $(B)/$*.vvp tb/tb_$*.sv
	@vvp -n $(B)/$*.vvp | grep -v 'VCD info'; exit $${PIPESTATUS[0]}
	@$(PY) verify/dv.py check $*

wave-%:
	gtkwave $(B)/$*.vcd

lint:
	@for m in $(DONE); do echo "lint $$m"; $(LINT) -y $(RTL) -y $(BOARD) --top-module $$m $$(ls {$(RTL),$(BOARD)}/$$m.sv 2>/dev/null) || exit 1; done

coeffs:
	$(PY) model/gen_coeffs.py

spice:
	@mkdir -p $(B)
	ngspice -b analog/spice/afe.cir -o $(B)/afe.log
	$(PY) verify/dv.py stim spice
	$(IV) -o $(B)/spice.vvp tb/tb_rx_chain.sv
	vvp -n $(B)/spice.vvp
	$(PY) verify/dv.py check spice

bit: $(B)/$(TOP).fs

$(B)/$(TOP).fs: $(BOARD)/$(TOP).sv $(BOARD)/$(TOP).cst $(SRCS)
	@mkdir -p $(B)
	yosys -q -l $(B)/$(TOP)_synth.log -p "read_verilog -sv $(BOARD)/$(TOP).sv $(SRCS); synth_gowin -top $(TOP) -json $(B)/$(TOP).json; stat"
	nextpnr-himbaechel --json $(B)/$(TOP).json --write $(B)/$(TOP)_pnr.json --device $(DEV) \
		--vopt family=GW2A-18C --vopt cst=$(BOARD)/$(TOP).cst --freq 27 --report $(B)/$(TOP)_report.json -l $(B)/$(TOP)_pnr.log -q
	gowin_pack -d GW2A-18C -o $@ $(B)/$(TOP)_pnr.json
	@$(PY) fpga/report.py $(B)/$(TOP)_report.json

prog: bit
	openFPGALoader -b tangnano20k $(B)/$(TOP).fs

flash: bit
	openFPGALoader -b tangnano20k -f $(B)/$(TOP).fs

clean:
	rm -rf $(B)
