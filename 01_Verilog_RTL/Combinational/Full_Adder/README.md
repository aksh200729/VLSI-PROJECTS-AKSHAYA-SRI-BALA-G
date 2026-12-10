# Full Adder – RTL to GDSII

## Project Overview
Implementation of a 1-bit Full Adder using Verilog HDL, followed by functional simulation, logic synthesis and physical design.

## Tools Used
- Verilog HDL
- Synopsys VCS – Functional Simulation
- Synopsys Verdi – Waveform Analysis
- Synopsys Design Compiler – Logic Synthesis
- Synopsys IC Compiler II – Physical Design
- Nangate45 Standard Cell Library

## Project Structure
- rtl/ – Full Adder RTL source
- tb/ – Verilog testbench
- simulation/ – Simulation-related evidence
- synthesis/ – Synthesized gate-level netlist and reports
- physical_design/ – Routed netlist, SDF, GDSII and reports

## Design
Inputs: A, B, Cin  
Outputs: Sum, Carry

Sum = A XOR B XOR Cin

Carry = AB + BCin + ACin

## Implementation Flow
1. RTL design using Verilog.
2. Functional simulation using Synopsys VCS.
3. Waveform analysis using Synopsys Verdi.
4. Logic synthesis using Design Compiler.
5. Gate-level netlist generation.
6. Physical design using IC Compiler II.
7. Placement and routing.
8. GDSII generation.

## Physical Design Verification
- Routing DRC: 0 violations reported.
- Open signal nets: 0.
- LVS: 2 open power nets reported (VDD and VSS). Full LVS closure is pending.
- Antenna analysis: Not performed because antenna rules were unavailable.

## Project Status
RTL-to-GDSII implementation artifacts generated. Power-net LVS closure remains pending.
