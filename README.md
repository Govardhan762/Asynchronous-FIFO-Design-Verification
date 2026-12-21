# Asynchronous FIFO Design and Verification

## Project Overview
This project focuses on the design and verification of an Asynchronous FIFO using SystemVerilog and Xilinx Vivado.

An Asynchronous FIFO allows data transfer between two independent clock domains using separate write and read clocks.

## Design Specifications
- Hardware Description Language: SystemVerilog
- Simulation Tool: Xilinx Vivado
- FIFO Data Width: 8 bits
- FIFO Address Width: 4 bits
- FIFO Depth: 16 locations
- Independent Write and Read Clocks
- Active-Low Reset

## Project Structure

```text
Asynchronous-FIFO-Design-Verification/
│
├── RTL/
│   └── async_fifo.sv
│
├── Testbench/
│   └── async_fifo_tb.sv
│
└── README.md
```

## Key Concepts
- Asynchronous FIFO Architecture
- Binary and Gray Code Pointers
- Clock Domain Crossing (CDC)
- Two-Flip-Flop Synchronization
- FIFO Full and Empty Detection
- SystemVerilog Testbench

## Verification Plan
- Reset operation
- Write operation
- Read operation
- FIFO full condition
- FIFO empty condition
- Overflow and underflow protection
- Independent clock operation
### Self-Checking Scoreboard
- Implemented a SystemVerilog queue-based scoreboard.
- Automatically compares expected and actual FIFO read data.
- Detects data mismatches and reports verification failures.
- Validates FIFO data integrity and ordering.

## Simulation Tool
Xilinx Vivado Simulator (XSim).
## Simulation Waveform

The following waveform demonstrates the asynchronous FIFO operation, including write and read transactions, FIFO full and empty conditions, and successful data verification using a self-checking scoreboard.
![Scoreboard Waveform](async_fifo_scoreboard_waveform.png)
![FIFO Simulation Waveform](async_fifo_waveform.png)

## Project Status
Completed – Asynchronous FIFO RTL design and functional verification with a self-checking SystemVerilog scoreboard.
