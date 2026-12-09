# 2:1 Multiplexer – Verilog RTL Design

## 1. Objective
Design and verify a 2:1 multiplexer using Verilog HDL.

## 2. Boolean Expression

\[
Y = \overline{S}A + SB
\]

## 3. Design Specifications

| Signal | Description |
|---|---|
| A | Data input 0 |
| B | Data input 1 |
| S | Select input |
| Y | Output |

## 4. RTL Implementation
The design uses a continuous assignment to implement the Boolean expression.

Source: `rtl/mux.v`

## 5. Verification
- Testbench: `testbench/mux_tb.v`
- All 8 possible input combinations tested.
- Simulation performed using Icarus Verilog.
- Waveform generated using VCD.
- Waveform inspected using GTKWave.

## 6. Tools
- Verilog HDL
- Icarus Verilog 12.0
- GTKWave 3.3.126
- Ubuntu 26.04 on WSL 2

## 7. Simulation Commands

```bash
iverilog -g2012 -o mux_sim rtl/mux.v testbench/mux_tb.v
vvp mux_sim
gtkwave mux.vcd
```

## 8. Expected Behaviour

- When S = 0, Y = A.
- When S = 1, Y = B.

## 9. Learning Outcomes
- Implemented a combinational logic circuit.
- Practiced Verilog module declaration and continuous assignments.
- Created and executed a testbench.
- Generated and inspected simulation waveforms.
