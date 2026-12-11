# ============================================================
# ModelSim Simulation Script - ECE 455 Project 5
# ============================================================

quit -sim
vlib work
vmap work work

# Step 1: Lab 1 base components
vcom -2002 -work work ALURegister.vhd
vcom -2002 -work work Multiplexer.vhd
vcom -2002 -work work TriStateBuffer.vhd
vcom -2002 -work work ALUKernel.vhd
vcom -2002 -work work ALU.vhd

# Step 2: Lab 3 base components
vcom -2002 -work work Multiplexer14.vhd
vcom -2002 -work work Register14.vhd
vcom -2002 -work work TriStateBuffer14.vhd
vcom -2002 -work work Program_Counter.vhd
vcom -2002 -work work increment.vhd
vcom -2002 -work work PC_Stack.vhd
vcom -2002 -work work Loop_Stack.vhd
vcom -2002 -work work Count_Stack.vhd
vcom -2002 -work work loop_comparator.vhd
vcom -2002 -work work Condition_Logic.vhd
vcom -2002 -work work Next_Address_Selector.vhd
vcom -2002 -work work Next_Address_Mux.vhd
vcom -2002 -work work program_sequencer.vhd

# Step 3: Project 5 components
vcom -2002 -work work mac.vhd
vcom -2002 -work work shifter.vhd
vcom -2002 -work work program_memory.vhd
vcom -2002 -work work controller.vhd
vcom -2002 -work work processor.vhd
vcom -2002 -work work final_dsp.vhd

# Step 4: Testbench
vcom -2002 -work work tb_final_dsp.vhd

# Load simulation
vsim -t ns work.tb_final_dsp

# Waveforms
add wave -divider "Clock and Reset"
add wave -radix binary /tb_final_dsp/clk_tb
add wave -radix binary /tb_final_dsp/rs_tb

add wave -divider "Program Memory"
add wave -radix hex /tb_final_dsp/DUT/PMA_bus
add wave -radix hex /tb_final_dsp/DUT/PMD_bus

add wave -divider "Data Bus"
add wave -radix hex /tb_final_dsp/DUT/DMD_bus

add wave -divider "Result Bus"
add wave -radix hex /tb_final_dsp/R_tb

add wave -divider "ALU Control"
add wave -radix hex /tb_final_dsp/DUT/ALU_Load
add wave -radix hex /tb_final_dsp/DUT/ALU_Sel
add wave -radix hex /tb_final_dsp/DUT/ALU_En
add wave -radix hex /tb_final_dsp/DUT/ALU_AMF

add wave -divider "MAC Control"
add wave -radix hex /tb_final_dsp/DUT/MAC_Load
add wave -radix hex /tb_final_dsp/DUT/MAC_Sel

add wave -divider "Shifter Control"
add wave -radix hex /tb_final_dsp/DUT/SHF_Load
add wave -radix hex /tb_final_dsp/DUT/SHF_offset

# Run
run 400ns
wave zoom full
echo "Done. Check PMA, PMD, DMD, R on waveform."
