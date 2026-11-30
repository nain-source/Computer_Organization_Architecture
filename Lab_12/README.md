# Lab 12 — Implementation of Control Unit

## Objective

Implement control units using finite state machines (FSMs):

1. A 4-bit processor control unit.
2. A control unit for the 32-bit RV32I processor.

The RV32I control unit decodes the instruction opcode, `funct3`, and `funct7[5]`, and generates the datapath control signals.

## Files

| File | Description |
|---|---|
| `control_unit_4bits.v` | 4-bit processor control unit and its testbench (`tb_control_unit_4bit`) |
| `Control_unit_32bit.v` | RV32I control unit and its testbench (`tb_control_unit_rv32`) |
| `4bit_control_unit.mpf` | ModelSim project containing both Verilog source files |

## Tools

- ModelSim for Verilog compilation and simulation.

## Task 1 — 4-bit Control Unit

The 4-bit control unit has four states:

| State | Encoding | Main output behavior |
|---|---|---|
| RESET | `00` | `clr = 1` |
| FETCH | `01` | Control outputs remain 0 |
| DECODE | `10` | `alu_control = opcode` |
| EXECUTE | `11` | `write_enable = 1`, `pc_inc = 1`, `select_data_source = 0` |

The state sequence is:

`RESET → FETCH → DECODE → EXECUTE → FETCH`

The testbench applies all eight 3-bit opcode values (`000` through `111`) and applies reset again during the simulation.

### Run Task 1

1. Open `4bit_control_unit.mpf` in ModelSim.
2. Compile `control_unit_4bits.v`.
3. Select `tb_control_unit_4bit` as the simulation top level.
4. Start the simulation and run it to completion.
5. Inspect `current_state`, `opcode`, `alu_control`, `write_enable`, `select_data_source`, `pc_inc`, and `clr`.

## Task 2 — RV32I Control Unit

The RV32I control unit uses these instruction groups:

| Instruction group | Opcode |
|---|---|
| R-type | `0110011` |
| I-type ALU | `0010011` |
| Load | `0000011` |
| Store | `0100011` |
| Branch | `1100011` |
| JAL | `1101111` |
| JALR | `1100111` |
| LUI | `0110111` |
| AUIPC | `0010111` |

The FSM has an `IDLE` state and separate states for the instruction groups. The state register updates on the rising edge of `clk` and returns to `IDLE` when `rst` is asserted. The control outputs are generated from the current state and the instruction fields.

### Control signal reference

| Signal | Width | Meaning |
|---|---:|---|
| `PCSel` | 1 | `0`: PC+4; `1`: ALU result |
| `ImmSel` | 3 | `000`: I, `001`: S, `010`: B, `011`: U, `100`: J |
| `RegWEn` | 1 | Register-file write enable |
| `BrUn` | 1 | `1`: unsigned branch comparison; `0`: signed |
| `BSel` | 1 | `0`: register `rs2`; `1`: immediate |
| `ASel` | 1 | `0`: register `rs1`; `1`: PC |
| `ALUSel` | 4 | Selects the ALU operation |
| `MemRW` | 1 | `0`: data-memory read; `1`: data-memory write |
| `WBSel` | 2 | `00`: memory data; `01`: ALU result; `10`: PC+4 |

### ALU selection codes

| `ALUSel` | Operation |
|---|---|
| `0000` | ADD |
| `0001` | SUB |
| `0010` | AND |
| `0011` | OR |
| `0100` | XOR |
| `0101` | SLL |
| `0110` | SRL |
| `0111` | SRA |
| `1000` | SLT |
| `1001` | SLTU |
| `1010` | BSEL |

`BSEL` passes the ALU B input to the output and is used by LUI.

### Run Task 2

1. Open `4bit_control_unit.mpf` in ModelSim.
2. Compile both Verilog files.
3. Select `tb_control_unit_rv32` as the simulation top level.
4. Start the simulation and run it to completion.
5. Inspect `i_inst`, `i_br_eq`, `i_br_lt`, `PCSel`, `ImmSel`, `RegWEn`, `BrUn`, `BSel`, `ASel`, `ALUSel`, `MemRW`, and `WBSel`.

The testbench covers arithmetic and logical instructions, load/store, branch conditions, JAL, JALR, LUI, and AUIPC. Branch tests provide `i_br_eq` and `i_br_lt` externally, as these signals come from the branch comparator.

## Notes

- The RV32I control unit is clocked because the lab task specifically asks for an FSM implementation. Its outputs become valid after the state-register clock edge.
- The branch comparator results are inputs to the control unit; branch comparison itself is not implemented inside this module.
- The testbench modules are included in their respective Verilog files.
