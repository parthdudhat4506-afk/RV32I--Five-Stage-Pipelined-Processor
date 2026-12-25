32-bit RV32I Five-Stage Pipelined Processor

Design and Verification Using Verilog HDL

Project Overview

This project focuses on the design and implementation of a 32-bit RISC-V (RV32I) five-stage pipelined processor using Verilog HDL.

The processor is organized into five stages:

1. Instruction Fetch (IF)
2. Instruction Decode (ID)
3. Execute (EX)
4. Memory Access (MEM)
5. Write Back (WB)

Key Features

- 32-bit processor datapath
- Five-stage pipeline architecture
- 32 × 32-bit Register File
- Arithmetic and Logic Unit (ALU)
- Immediate Generator
- Hazard Detection Unit
- Data Forwarding Unit
- Pipeline Stall and Flush Control
- Conditional Branch Handling
- JAL and JALR Support
- Load and Store Operations

Technology Stack

Tool| Purpose
Verilog HDL| RTL Design
Icarus Verilog| Simulation
GTKWave| Waveform Analysis
Visual Studio Code| Code Development
GitHub| Version Control and Project Hosting

Verification Results

Combined integration testbench:

- PASS: 17
- FAIL: 0

The integration tests cover selected ALU, memory, forwarding, hazard, branch and jump operations.

Project Architecture

The processor follows the five-stage pipeline:

"IF → ID → EX → MEM → WB"

Learning Outcomes

- Understanding RISC-V processor architecture
- RTL design using Verilog HDL
- Five-stage pipeline integration
- Data hazard handling and forwarding
- Functional simulation and waveform analysis

Future Scope

- Expanded RV32I instruction support
- Cache implementation
- Advanced verification
- FPGA implementation

## Author

**Parth Dudhat**

Electronics and Communication Engineering (ECE)

CHARUSAT University
