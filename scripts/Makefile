ROOT := $(abspath ..)
BUILD := $(ROOT)/build
XVLOG ?= xvlog
XELAB ?= xelab
XSIM ?= xsim
VIVADO ?= vivado
SLANG ?= slang
IVERILOG ?= iverilog
VVP ?= vvp

TOP ?= top_level_design
TB_TOP ?= Video_timing_tb

SV_SOURCES := $(wildcard $(ROOT)/src/rtl/*.sv)
TB_SOURCES := $(wildcard $(ROOT)/src/testbench/*.sv)
TB_RTL_SOURCES ?= $(ROOT)/src/rtl/video_timing.sv
SLANG_FLAGS ?= --lint-only
IVERILOG_FLAGS ?= -g2012

.PHONY: all lint compile compile-iverilog sim sim-iverilog project clean check-lint check-compile-tools check-sim-tools check-iverilog-tools
all: lint

check-lint:
	@command -v $(SLANG) >/dev/null || { echo "Missing $(SLANG); install slang or add it to PATH"; exit 1; }

lint: check-lint
	@mkdir -p $(BUILD)
	@$(SLANG) $(SLANG_FLAGS) $(SV_SOURCES) $(TB_SOURCES)

check-compile-tools:
	@command -v $(XVLOG) >/dev/null || { echo "Missing $(XVLOG); source Vivado settings64.sh"; exit 1; }

check-sim-tools: check-compile-tools
	@command -v $(XELAB) >/dev/null || { echo "Missing $(XELAB); source Vivado settings64.sh"; exit 1; }
	@command -v $(XSIM) >/dev/null || { echo "Missing $(XSIM); source Vivado settings64.sh"; exit 1; }

check-iverilog-tools:
	@command -v $(IVERILOG) >/dev/null || { echo "Missing $(IVERILOG); install Icarus Verilog or add it to PATH"; exit 1; }
	@command -v $(VVP) >/dev/null || { echo "Missing $(VVP); install Icarus Verilog or add it to PATH"; exit 1; }

compile: check-compile-tools
	@mkdir -p $(BUILD)
	@cd $(BUILD) && $(XVLOG) -sv -work work -f ../scripts/filelist_sv.f

sim: compile check-sim-tools
	@cd $(BUILD) && $(XVLOG) -sv -work work -f ../scripts/filelist_tb.f
	@cd $(BUILD) && $(XELAB) -debug typical work.$(TB_TOP) -s $(TB_TOP)
	@cd $(BUILD) && { \
		$(XSIM) $(TB_TOP) -runall > xsim_run.log 2>&1; status=$$?; \
		cat xsim_run.log; \
		if [ $$status -ne 0 ] || grep -q "ERROR: unexpected exception" xsim_run.log; then exit 1; fi; \
	}

# Open-source compilation and simulation alternatives.
compile-iverilog: check-iverilog-tools
	@mkdir -p $(BUILD)
	$(IVERILOG) $(IVERILOG_FLAGS) -s $(TOP) -t null $(SV_SOURCES)

# Override TB_TOP for another testbench.
sim-iverilog: check-iverilog-tools
	@mkdir -p $(BUILD)
	$(IVERILOG) $(IVERILOG_FLAGS) -s $(TB_TOP) -o $(BUILD)/$(TB_TOP).vvp $(TB_RTL_SOURCES) $(TB_SOURCES)
	$(VVP) $(BUILD)/$(TB_TOP).vvp

project:
	@command -v $(VIVADO) >/dev/null || { echo "Missing $(VIVADO); source Vivado settings64.sh"; exit 1; }
	@$(VIVADO) -mode batch -source $(ROOT)/scripts/create_project.tcl

clean:
	rm -rf $(BUILD) $(ROOT)/vivado .Xil
