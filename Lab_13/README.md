# Lab 13 — Single-Cycle RISC-V Processor

## Objective
Design and implement a 32-bit single-cycle RISC-V processor using Verilog and Logisim by integrating the datapath, control unit, register file, ALU, instruction memory and data memory.

## Tasks
1. Integrate all processor components into a complete single-cycle datapath.
2. Implement instruction decoding and control signal generation.
3. Support arithmetic, logical, shift, load, store, branch and jump instructions.
4. Implement immediate generation and register writeback.
5. Simulate the processor in ModelSim using a Verilog testbench.
6. Implement and simulate the complete processor in Logisim.

## Files

| File | Description |
|---|---|
| `ALU.v` | 32-bit Arithmetic Logic Unit |
| `Branch_Comparator.v` | Signed and unsigned branch comparisons |
| `Control_Unit.v` | Instruction decoding and control signal generation |
| `DataPath.v` | Integration of processor components |
| `DataPath_Muxes.v` | ALU input and writeback multiplexers |
| `Data_Memory.v` | Data memory with byte, halfword and word operations |
| `Immediate_Generator.v` | Immediate generation for different instruction formats |
| `Instruction_Memory.v` | Instruction storage and fetching |
| `Program_Counter.v` | Program counter and next PC selection |
| `Register_File.v` | 32 × 32-bit register file |
| `Processor_Top.v` | Top-level processor module |
| `Processor_TB.v` | Processor simulation testbench |
| `Processor.mpf` | ModelSim project file |
| `Processor.circ` | Complete Logisim processor circuit |
| `RV32I_Full_Test.txt` | Hexadecimal instructions for Verilog |
| `RV32I_Full_Test_Logisim.txt` | Hexadecimal instructions for Logisim |

## Tools

- ModelSim
- Logisim 2.7.1

## Supported Instructions

| Instruction Type | Instructions |
|---|---|
| R-Type | ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU |
| I-Type | ADDI, ANDI, ORI, XORI, SLLI, SRLI, SRAI, SLTI, SLTIU |
| Load | LB, LH, LW, LBU, LHU |
| Store | SB, SH, SW |
| Branch | BEQ, BNE, BLT, BGE, BLTU, BGEU |
| Jump | JAL, JALR |
| U-Type | LUI, AUIPC |

## ModelSim Library Setup

The generated `work/` folder is not included. Before compiling on a new computer, open the ModelSim Transcript in this lab folder and run `vlib work` once. If `work` already exists, skip this command. Then compile all required Verilog files.

## Running and Testing in ModelSim

1. Open `Processor.mpf` in ModelSim.
2. Set the working directory to `Lab_13`.
3. Compile all Verilog files.
4. Select `tb_processor` as the simulation top-level module.
5. Select `tb_processor` from the simulation hierarchy.
6. Select all signals in the Objects window using Ctrl+A.
7. Right-click and select **Add Wave**.
8. Set the appropriate radix for the signals.
9. Run the simulation using **Run All**.
10. Observe the execution of instructions through the Wave window.

## Waveform Analysis

| Component | Signals |
|---|---|
| Clock and Reset | `clk`, `reset` |
| Program Counter | `pc`, `pc4`, `next_pc`, `target`, `PCSel` |
| Instruction Memory | `inst` |
| Register File | `rs1`, `rs2`, `rd`, `DataA`, `DataB`, `RegWEn` |
| Register Contents | `x0`–`x31` |
| Immediate Generator | `ImmSel`, `Imm` |
| ALU Input Selection | `ASel`, `BSel`, `ALU_A`, `ALU_B` |
| ALU | `ALUSel`, `alu_result`, `alu_zero` |
| Branch Comparator | `BrUn`, `BrEq`, `BrLT` |
| Data Memory | `MemRW`, `i_addr`, `i_data`, `widx`, `boff`, `word`, `wnew`, `Mem_Data` |
| Writeback | `WBSel`, `wb`, `rd`, `RegWEn` |

### Recommended Radix

| Signals | Radix |
|---|---|
| Instructions and memory addresses | Hexadecimal |
| Register contents and data values | Hexadecimal or Signed Decimal |
| Register addresses | Unsigned Decimal |
| Control signals | Binary |
| Memory word index | Unsigned Decimal |

Observe the datapath signals before each rising clock edge and the updated program counter, register contents and memory values after the rising clock edge.

## Running and Testing in Logisim

1. Open `Processor.circ` in Logisim.
2. Select the `Instruction_Memory` subcircuit.
3. Right-click the ROM and select **Edit Contents**.
4. Select **File → Open** in the ROM editor.
5. Load `RV32I_Full_Test_Logisim.txt`.
6. Return to the `Processor` circuit.
7. Reset the simulation and apply clock pulses using the Poke tool or enable automatic clock ticks.
8. Observe the execution of instructions through the connected processor components.

## Changing the Instructions

The provided text files contain sample instructions that can be replaced with any supported RISC-V instructions.

Write the required assembly instructions and convert them into their corresponding 32-bit hexadecimal machine codes using a RISC-V assembler such as Venus.

### Example

| Assembly Instruction | Hexadecimal Machine Code |
|---|---|
| `ADDI x5, x0, 7` | `00700293` |
| `ADDI x6, x0, 5` | `00500313` |
| `ADD x7, x5, x6` | `006283B3` |

### Verilog Instruction File

Open `RV32I_Full_Test.txt` and replace its contents with the required hexadecimal instructions in the following format.

```text
00700293
00500313
006283B3
```
- Enter one 32-bit hexadecimal instruction per line.
- Do not include the `0x` prefix or any header.
- Save the file and restart the simulation.
- The instruction memory automatically loads the instructions using `$readmemh`.

### Logisim Instruction File

Open `RV32I_Full_Test_Logisim.txt` and replace the hexadecimal instructions while keeping the `v2.0 raw` header.

```text
v2.0 raw
00700293
00500313
006283B3
```

- Keep `v2.0 raw` as the first line.
- Enter the hexadecimal instructions in the required execution order.
- Save the file and reload it into the instruction ROM.

Each instruction occupies 4 bytes. The program counter advances by 4 bytes during sequential execution.

To execute the same program in both implementations, use the same hexadecimal instructions in the same order in both text files.

## Concepts Covered
- Single-cycle processor architecture
- Instruction fetching and decoding
- Control signal generation
- Register file organization
- Immediate generation
- Arithmetic and logical operations
- Branching and jumping
- Data memory addressing
- Load and store operations
- Register writeback
- Datapath integration
- Waveform analysis