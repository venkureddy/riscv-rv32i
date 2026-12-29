all: alu regfile decode cpu
alu:
	iverilog -g2012 -o sim.out rtl/alu.v tb/tb_alu.v && vvp sim.out
regfile:
	iverilog -g2012 -o sim.out rtl/regfile.v tb/tb_regfile.v && vvp sim.out
decode:
	iverilog -g2012 -o sim.out rtl/imm_gen.v rtl/control.v tb/tb_decode.v && vvp sim.out
cpu:
	iverilog -g2012 -o sim.out rtl/*.v tb/tb_cpu.v && vvp sim.out
synth:
	mkdir -p results
	yosys -p "read_verilog rtl/cpu_core.v rtl/control.v rtl/imm_gen.v rtl/regfile.v rtl/alu.v rtl/branch_unit.v; synth -top cpu_core -flatten; check; stat" > results/yosys.log
	grep -A 40 "Printing statistics" results/yosys.log | tail -30
