# Complete ALU Test Script
# Run: do run.do

# Clean everything
vdel -all
vlib work

echo ""
echo "========================================"
echo "Compiling Fresh ALU Project"
echo "========================================"
echo ""

# Compile components
echo "Compiling components..."
vcom -93 ALURegister.vhd
vcom -93 Multiplexer.vhd
vcom -93 TriStateBuffer.vhd
vcom -93 Display.vhd
vcom -93 ALUKernel.vhd

# Compile ALU
echo "Compiling ALU..."
vcom -93 ALU.vhd

# Compile testbench
echo "Compiling testbench..."
vcom -93 ALU_tb.vhd

# Start simulation with debug
echo ""
echo "Starting simulation..."
vsim -voptargs=+acc -t ns work.alu_tb

# Add comprehensive waves
add wave -noupdate -divider "========== CLOCK & STATE =========="
add wave -noupdate /alu_tb/CLK
add wave -noupdate -radix unsigned /alu_tb/uut/state

add wave -noupdate -divider "========== INPUTS (Hardcoded) =========="
add wave -noupdate -radix hex /alu_tb/uut/AX0_o
add wave -noupdate -radix hex /alu_tb/uut/AX1_o
add wave -noupdate -radix hex /alu_tb/uut/AY0_o
add wave -noupdate -radix hex /alu_tb/uut/AY1_o

add wave -noupdate -divider "========== CONTROL SIGNALS =========="
add wave -noupdate /alu_tb/uut/Load_AR
add wave -noupdate /alu_tb/uut/Load_AF
add wave -noupdate /alu_tb/uut/En_AR
add wave -noupdate /alu_tb/uut/En_AF

add wave -noupdate -divider "========== DATAPATH =========="
add wave -noupdate -radix hex -label "S4 (X)" /alu_tb/uut/S4
add wave -noupdate -radix hex -label "S10 (Y)" /alu_tb/uut/S10
add wave -noupdate -radix hex -label "S12 (Result)" /alu_tb/uut/S12

add wave -noupdate -divider "========== R_BUS =========="
add wave -noupdate -radix hex /alu_tb/uut/R_bus

add wave -noupdate -divider "========== REGISTERS =========="
add wave -noupdate -radix hex /alu_tb/uut/AR_o
add wave -noupdate -radix hex /alu_tb/uut/AF_o

add wave -noupdate -divider "========== OUTPUTS =========="
add wave -noupdate -radix hex /alu_tb/alu_out
add wave -noupdate -radix hex /alu_tb/R
add wave -noupdate -radix binary /alu_tb/HEX0

# Run
run 200 ns
wave zoom full

echo ""
echo "========================================"
echo "Simulation Complete!"
echo "========================================"
echo ""
echo "Check Console for PASS/FAIL results"
echo ""
echo "Expected Results:"
echo "  State 1: alu_out = 0x0018 (24)"
echo "  State 2: alu_out = 0x001F (31)"
echo "  State 3: alu_out = 0x0024 (36)"
echo ""
echo "========================================"
