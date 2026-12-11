# MAC Demo Simulation Script
# Run: do run.do

# Clean and create work library
vdel -all
vlib work

echo ""
echo "========================================"
echo "Compiling MAC Project"
echo "========================================"
echo ""

# Compile components
echo "Compiling components..."
vcom -93 ALURegister.vhd
vcom -93 MACRegister.vhd
vcom -93 Multiplexer.vhd
vcom -93 TriStateBuffer.vhd
vcom -93 Display.vhd
vcom -93 MACKernel.vhd

# Compile MAC
echo "Compiling MAC..."
vcom -93 MAC.vhd

# Compile testbench
echo "Compiling testbench..."
vcom -93 MAC_tb.vhd

# Start simulation with debug
echo ""
echo "Starting simulation..."
vsim -voptargs=+acc -t ns work.mac_tb

# Add waveforms
add wave -noupdate -divider "========== CLOCK & STATE =========="
add wave -noupdate /mac_tb/CLK
add wave -noupdate -radix unsigned /mac_tb/uut/state

add wave -noupdate -divider "========== HARDCODED INPUTS =========="
add wave -noupdate -radix unsigned -label "MX0 (3)" /mac_tb/uut/MX0_o
add wave -noupdate -radix unsigned -label "MX1 (4)" /mac_tb/uut/MX1_o
add wave -noupdate -radix unsigned -label "MY0 (5)" /mac_tb/uut/MY0_o
add wave -noupdate -radix unsigned -label "MY1 (6)" /mac_tb/uut/MY1_o

add wave -noupdate -divider "========== MAC INPUTS =========="
add wave -noupdate -radix unsigned -label "X" /mac_tb/uut/X_input
add wave -noupdate -radix unsigned -label "Y" /mac_tb/uut/Y_input
add wave -noupdate -radix binary -label "AMF" /mac_tb/uut/AMF_int

add wave -noupdate -divider "========== MAC RESULT =========="
add wave -noupdate -radix unsigned -label "MR_result" /mac_tb/uut/MR_result

add wave -noupdate -divider "========== MR REGISTER =========="
add wave -noupdate -radix unsigned /mac_tb/uut/MR_o
add wave -noupdate /mac_tb/uut/Load_MR

add wave -noupdate -divider "========== OUTPUT =========="
add wave -noupdate -radix unsigned /mac_tb/mac_out
add wave -noupdate -radix binary /mac_tb/HEX0

# Run
run 200 ns
wave zoom full

echo ""
echo "========================================"
echo "Simulation Complete!"
echo "========================================"
echo ""
echo "Expected Results:"
echo "  State 0: MR = 0"
echo "  State 1: MR = 4 * 5 = 20"
echo "  State 2: MR = 20 + 3 * 6 = 38"
echo ""
echo "Check waveform:"
echo "  - After clock 1: MR_o should be 20"
echo "  - After clock 2: MR_o should be 38"
echo ""
echo "========================================"
