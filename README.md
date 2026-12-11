# 16-bit DSP Processor with Built-In Self-Test

A 16-bit digital signal processor designed in VHDL for ECE 455 (Digital Systems Design and Test) at the University of Miami, Spring 2026. Each block was built and verified on its own, then integrated into one processor and brought up on a DE1-SoC FPGA. The last lab adds built-in self-test (BIST) so the ALU can check itself for faults.

**Tools:** VHDL, Intel Quartus Prime, ModelSim, DE1-SoC (Cyclone V)

## Labs

| Folder | Block | What it does |
|---|---|---|
| [`lab1-alu`](lab1-alu) | Arithmetic logic unit | ALU kernel with registered inputs and outputs, a tri-state bus interface, a control state machine and a 7-segment display driver for testing on the board |
| [`lab2-mac`](lab2-mac) | Multiply-accumulate unit | MAC kernel and registers for the multiply-and-add operations at the heart of DSP work |
| [`lab3-program-sequencer`](lab3-program-sequencer) | Program sequencer | Program counter, next-address selection, condition logic, and stacks for subroutines, loops and counters |
| [`lab4-data-address-generator`](lab4-data-address-generator) | Data address generator | Address registers with an adder, modulus addressing for circular buffers and bit-reverse addressing for FFT-style access |
| [`lab5-dsp-integration`](lab5-dsp-integration) | Full DSP | ALU, MAC, shifter and program sequencer integrated with a controller and program memory (`final_dsp.vhd`), with a full-system testbench |
| [`lab6-bist`](lab6-bist) | Built-in self-test | LFSR and MISR wrapped around the ALU kernel so it can test itself |

## Verification

Each lab has its own self-checking ModelSim testbench (`*_tb.vhd` / `tb*.vhd`), so wrong outputs are flagged automatically instead of read by eye from waveforms. Blocks were verified individually before integration, then the integrated processor was tested with `tb_final_dsp.vhd`.

## Built-in self-test (Lab 6)

- A **38-bit LFSR** generates pseudo-random test patterns that drive the ALU kernel's inputs.
- A **21-bit MISR** compresses the ALU's outputs into a single signature over the test run.
- At the end of the run, the signature is compared with a known-good value (`0x05A27F` truncated to 21 bits). A match means the ALU passed.

To check that the BIST works, I injected a fault into the ALU kernel. The signature stopped matching, and when the fault was removed it matched again. That shows the circuit can detect its own faults without outside test equipment. Full write-up with waveforms: [`lab6-bist/BIST_results.pdf`](lab6-bist/BIST_results.pdf).

## Running a simulation

1. Open ModelSim and create a project in the lab's folder.
2. Add all `.vhd` files from that folder and compile.
3. Simulate the testbench. Labs with a `.do` script (for example `run.do` or `sim_final_dsp.do`) can be run with `do <script>.do`.
