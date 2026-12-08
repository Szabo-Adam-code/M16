# M16 - Minimal 16-bit RISC Processor

![SystemVerilog](https://img.shields.io/badge/HDL-SystemVerilog-1f425f.svg)
![Architecture](https://img.shields.io/badge/Architecture-Harvard-blue.svg)
![Processor](https://img.shields.io/badge/Processor-16--bit%20RISC-green.svg)

## Overview

M16 is a minimal 16-bit RISC processor implemented in SystemVerilog. The project was developed as a digital systems and processor architecture exercise and follows a Harvard architecture, using separate instruction and data memories.

The design implements the main building blocks of a simple CPU:

- a program counter;
- a 32-bit instruction memory;
- a 16-bit data memory;
- a 16-register x 16-bit register file;
- an arithmetic and logic unit (ALU);
- a register/operand-processing unit (RALU);
- processor control logic;
- jump, conditional jump, load, store and halt behavior.

The repository is also a practical demonstration of how a processor executes machine instructions step by step: fetch, decode, operand selection, execution, write-back and program-counter update.

## Learning objectives

This project helped me practice and consolidate:

- SystemVerilog syntax and synthesizable RTL design;
- combinational logic with `always_comb`;
- sequential logic with `always_ff @(posedge clock)`;
- the difference between combinational datapath logic and clocked state;
- processor fundamentals: ALU, registers, program counter and control signals;
- instruction-set architecture and binary instruction encoding;
- register addressing and write-enable control;
- separate instruction and data paths in a Harvard architecture;
- hierarchical hardware design and module integration;
- writing machine-code instructions directly into instruction memory;
- designing a small processor before extending it with more features.

## Architecture

The processor is a non-pipelined RISC design. Instructions and data use separate memories, so the design follows the Harvard architecture model.

```text
                         +------------------+
                         | Instruction      |
                         | Memory           |
                         | 256 x 32 bits    |
                         +--------+---------+
                                  |
                                  v
                         +------------------+
                         | Processor / PC   |
                         | Decode & control  |
                         +--------+---------+
                                  |
                                  v
                         +------------------+
                         | RALU             |
                         | Register File    |
                         | + ALU + Z flag   |
                         +---+----------+---+
                             |          |
                  read/write |          | result
                             v          v
                         +------------------+
                         | Data Memory      |
                         | 65536 x 16 bits  |
                         +------------------+
```

### Main datapath characteristics

| Component | Width / size | Purpose |
|---|---:|---|
| Instruction word | 32 bits | Encodes opcode, register addresses and immediate value |
| Data word | 16 bits | Main operand and memory-data width |
| Program counter | 8 bits | Selects one of 256 instruction-memory locations |
| Register file | 16 x 16 bits | Two combinational reads and one clocked write |
| Instruction memory | 256 x 32 bits | Stores the program executed by the processor |
| Data memory | 65,536 x 16 bits | Stores values accessed by load/store instructions |
| Opcode | 4 bits | Selects the processor operation |

## Instruction format

Every instruction is 32 bits wide:

```text
31          28 27          24 23          20 19          16 15           0
+--------------+--------------+--------------+--------------+---------------+
|    opcode    | destination  |  operand 0   |  operand 1   | immediate/value|
|     4 bits   |    4 bits    |    4 bits    |    4 bits    |    16 bits    |
+--------------+--------------+--------------+--------------+---------------+
```

The exact meaning of the fields depends on the opcode. Arithmetic and logical operations use register addresses, while immediate, branch and memory operations use the 16-bit value field.

## Implemented instruction set

| Opcode | Instruction | Behavior |
|---:|---|---|
| `0` | NOP | No operation |
| `1` | ADD | `R[dest] = R[op0] + R[op1]` |
| `2` | SUB | `R[dest] = R[op0] - R[op1]` |
| `3` | MULT | `R[dest] = R[op0] * R[op1]` |
| `4` | SHIFT RIGHT 1 | `R[dest] = R[op1] >> 1` |
| `6` | AND | `R[dest] = R[op0] & R[op1]` |
| `7` | OR | `R[dest] = R[op0] \| R[op1]` |
| `8` | XOR | `R[dest] = R[op0] ^ R[op1]` |
| `10` | VALUE LOAD | `R[dest] = immediate` |
| `11` | JMP | `PC = immediate` |
| `12` | JMPZ | If the zero flag is set, `PC = immediate` |
| `13` | WRITE MEM / STORE | `MEM[R[op1]] = R[op0]` |
| `14` | READ MEM / LOAD | `R[dest] = MEM[R[op0]]` |
| `15` | HALT | Keeps the program counter unchanged |

Opcodes `5` and `9` are reserved in the current implementation.

## Module structure

### `basic_computer.sv`

Top-level integration module. It connects the processor to instruction memory and data memory and exposes the clock and reset inputs.

### `Procesor.sv`

Implements the processor control path and program counter. It decodes the opcode, generates register-file and data-memory write enables, selects jump behavior and updates the PC.

### `RALU.sv`

Connects the register file and ALU. It selects the second ALU operand from a register, an immediate value, or data memory, and registers the zero flag for conditional branching.

### `ALU.sv`

Performs arithmetic, logical, shift, pass-through and conditional operations. It also generates the zero result flag.

### `REGISTER_FILE.sv`

Implements sixteen 16-bit registers. Register reads are combinational and register writes occur on the rising edge of the clock when `w_en` is active.

### `instr_mem.sv`

Defines the instruction memory as 256 words of 32 bits. Instructions are selected by the 8-bit program-counter address.

### `data_mem.sv`

Defines the data memory as 65,536 words of 16 bits. Reads are combinational and writes occur on the rising edge of the clock when enabled.

## How the processor works

1. The program counter selects an instruction from instruction memory.
2. The 32-bit instruction is split into opcode, register addresses and immediate value fields.
3. The processor generates the control signals required by the opcode.
4. The RALU reads register operands and selects the correct second operand.
5. The ALU performs the requested operation.
6. Results are written to the register file or data memory on the clock edge.
7. The PC increments for normal instructions, jumps to the immediate value for jump instructions, or remains unchanged for `HALT`.

For `JMPZ`, the ALU zero result is stored in a clocked zero flag and used by the processor control logic to decide whether the branch is taken.

## Testing and verification approach

The intended verification flow is simulation in a SystemVerilog-capable HDL tool such as Vivado Simulator, Questa or another compatible simulator:

1. Instantiate `basic_computer` in a testbench.
2. Generate a clock and apply reset.
3. Initialize the instruction memory with 32-bit machine-code words.
4. Load values using `VALUE LOAD`.
5. Execute arithmetic and logical instructions.
6. Exercise `STORE`, `LOAD`, `JMP`, `JMPZ` and `HALT`.
7. Inspect register-file values, data-memory locations, the PC and the zero flag in the waveform viewer.

A representative instruction-memory program starts with a value-load instruction, followed by NOP or arithmetic instructions, and ends with `HALT`. This approach verifies instruction decoding, register writes, ALU results, memory access and program-counter control.

> Note: the current repository contains the RTL source and Vivado project files, but it does not include a standalone testbench or automated CI simulation. The verification section documents the reproducible simulation method rather than claiming an automated test suite.

## Tools and technologies

- SystemVerilog
- Vivado project format (`.xpr`)
- RTL / synthesizable digital design
- HDL simulation and waveform-based debugging
- Git and GitHub

## Project structure

```text
M16/
├── Procesor_CID2.srcs/
│   └── sources_1/new/
│       ├── ALU.sv
│       ├── Procesor.sv
│       ├── RALU.sv
│       ├── REGISTER_FILE.sv
│       ├── basic_computer.sv
│       ├── data_mem.sv
│       └── instr_mem.sv
├── Procesor_CID2.xpr
└── README.md
```

## Current limitations and possible improvements

- There is no pipeline, so instructions are executed sequentially.
- Instruction and data memories are modeled as simple RTL arrays.
- The instruction memory is not initialized by the RTL modules themselves; a testbench or initialization mechanism must provide the program.
- The current project does not include a separate automated testbench or coverage report.
- Additional instructions, formal assertions, reset initialization for memories/registers and a complete automated regression suite could be added in future versions.

## Portfolio summary

This project demonstrates practical experience with SystemVerilog RTL, CPU datapath design, instruction decoding, register files, ALU design, synchronous state updates, memory interfacing and Harvard architecture. It also shows the ability to translate an ISA specification into a working hierarchical hardware implementation.

## Repository

[View the M16 processor on GitHub](https://github.com/Szabo-Adam-code/M16)
