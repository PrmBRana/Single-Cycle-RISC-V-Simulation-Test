# RISC-V Single Cycle Processor variables
PROJECT = riscv_single_cycle
SOURCES = scr/ALU.v scr/control.v scr/Data_Mem.v scr/imm.v scr/Ins_Mem.v scr/Mux.v scr/PC_incre.v scr/Program_Counter.v scr/Reg_file.v scr/top.v

# COCOTB variables
export COCOTB_REDUCED_LOG_FMT=1
export PYTHONPATH := test:$(PYTHONPATH)
export LIBPYTHON_LOC=$(shell cocotb-config --libpython)

all: test_single

# if you run rules with NOASSERT=1 it will set PYTHONOPTIMIZE, which turns off assertions in the tests

# test_single:
# 	rm -rf sim_build/
# 	mkdir sim_build/
# 	iverilog -o sim_build/sim.vvp -s top -s dump -g2012 scr/ALU_cnt.v scr/ALU.v scr/control.v scr/Data_Mem.v scr/imm.v scr/Ins_Mem.v scr/Mux.v scr/PC_incre.v scr/Program_Counter.v scr/Reg_file.v scr/top.v test/single_dump.v
# 	PYTHONOPTIMIZE=${NOASSERT} MODULE=test.test_single vvp -M $(cocotb-config --prefix)/cocotb/libs -m libcocotbvpi_icarus sim_build/sim.vvp
# 	! grep failure results.xml
test_single:
	rm -rf sim_build/
	mkdir sim_build/
	iverilog -o sim_build/sim.vvp -s top -s dump -g2012 scr/ALU.v scr/control.v scr/Data_Mem.v scr/imm.v scr/Ins_Mem.v scr/Mux.v scr/PC_incre.v scr/Program_Counter.v scr/Reg_file.v scr/top.v test/single_dump.v
	PYTHONOPTIMIZE=${NOASSERT} MODULE=test.test_single vvp -M $$(cocotb-config --prefix)/cocotb/libs -m libcocotbvpi_icarus sim_build/sim.vvp
	! grep failure results.xml

show_waveform: top.vcd
	gtkwave top.vcd

# general recipes
lint:
	verible-verilog-lint scr/*v --rules_config verible.rules

clean:
	rm -rf *vcd sim_build test/__pycache__ results.xml

.PHONY: clean