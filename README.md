# 5-Stage Pipelined RISC-V Processor (RV32I)

A 32-bit RISC-V processor written in SystemVerilog with a classic 5-stage pipeline,
full data forwarding, load-use stalling, and branch/jump flushing. It's verified with
self-checking testbenches in the Vivado 2025.2 simulator (xsim).

**Status:** all 21 testbench checks pass (see [docs/sim_results.txt](docs/sim_results.txt)).

---

## Pipeline overview

```mermaid
flowchart LR
    IF["IF<br/>PC + instruction memory"] --> R1[["IF/ID"]]
    R1 --> ID["ID<br/>control unit, register file,<br/>immediate generator"]
    ID --> R2[["ID/EX"]]
    R2 --> EX["EX<br/>ALU, branch comparator,<br/>target adders"]
    EX --> R3[["EX/MEM"]]
    R3 --> MEM["MEM<br/>data memory"]
    MEM --> R4[["MEM/WB"]]
    R4 --> WB["WB<br/>write-back mux"]

    R3 -. "forward (EX/MEM)" .-> EX
    R4 -. "forward (MEM/WB)" .-> EX
    WB -. "write-through" .-> ID
    EX -. "branch/jump taken: flush IF/ID + ID/EX, redirect PC" .-> IF
```

| Stage | What happens |
|---|---|
| **IF**  | PC selects the instruction; next PC = PC + 4, or the branch/jump target from EX |
| **ID**  | Decode, register read (with write-through bypass), immediate generation, load-use hazard detection |
| **EX**  | ALU operation with forwarded operands, branch condition check, JAL/JALR/branch target calculation |
| **MEM** | Data memory read/write |
| **WB**  | Selects ALU result, load data, PC + 4, PC + imm (AUIPC) or imm (LUI), and writes it to the register file |

## Supported instructions

| Type | Instructions |
|---|---|
| R-type | `add sub and or xor sll srl sra slt sltu` |
| I-type ALU | `addi andi ori xori slli srli srai slti sltiu` |
| Load / Store | `lw`, `sw` |
| Branch | `beq bne blt bge bltu bgeu` |
| Jump | `jal`, `jalr` |
| Upper immediate | `lui`, `auipc` |

**Not implemented yet:** byte and halfword memory access (`lb lh lbu lhu sb sh`), and the
`fence`, `ecall`/`ebreak` and CSR instructions. Data memory is 256 words and is addressed
by word.

## Hazard handling

| Hazard | Solution | Module |
|---|---|---|
| Result used by the next 1–2 instructions | Forward from EX/MEM or MEM/WB into the ALU inputs | `frwding_unit.sv`, `top_module.sv` |
| Result used 3 instructions later | Register-file write-through: a read returns the value being written in the same cycle | `register_file.sv` |
| Load followed by a dependent instruction | Stall 1 cycle (hold PC and IF/ID, insert a bubble into ID/EX), then forward from MEM/WB | `hazard_detection.sv` |
| Taken branch, `jal`, `jalr` | Resolved in EX; flush IF/ID and ID/EX (2-cycle penalty) | `flush_logic.sv` |
| Forwarding LUI / AUIPC / JAL / JALR results | EX/MEM forwards the real write-back value (imm, PC + imm, PC + 4), not the raw ALU output | `top_module.sv` |

## Repository layout

```
rtl/                    design sources (top: top_module)
  top_module.sv         pipeline datapath, muxes and forwarding
  ProgramCounter.sv     PC register with stall enable
  instruction_memory.sv 256 x 32 instruction ROM
  IF_ID.sv ID_EX.sv EX_MEM.sv MEM_WB.sv   pipeline registers
  cntrl_unit.sv         main decoder
  imm_gen.sv            I/S/B/J/U immediate generator
  register_file.sv      32 x 32, x0 hard-wired to 0, write-through
  alu.sv alu_cntrl.sv   ALU and ALU decoder
  branch_comparator.sv  beq/bne/blt/bge/bltu/bgeu
  frwding_unit.sv       forwarding select logic
  hazard_detection.sv   load-use stall
  flush_logic.sv        branch/jump flush
  data_count.sv         256 x 32 data memory
  adder.sv              32-bit adder
tb/
  tb_basic.sv           ALU, load/store, load-use, branch, jal/jalr, lui/auipc (13 checks)
  tb_hazards.sv         forwarding and hazard corner cases (8 checks)
sim/
  run_sim.bat           compile + elaborate + run with xsim
docs/
  sim_results.txt       output of the latest run
```

## Running the simulation

**Command line (Windows):**

```bat
<Vivado install>\settings64.bat
sim\run_sim.bat              :: runs both testbenches
sim\run_sim.bat tb_hazards   :: runs one testbench
```

**Vivado GUI:** create a project, add `rtl/*.sv` as design sources and `tb/*.sv` as
simulation sources, set `tb_basic` or `tb_hazards` as the simulation top, then run
**Behavioral Simulation**. The result appears in the Tcl console.

Each testbench loads a hand-assembled RV32I program into instruction memory, runs it
until a marker instruction reaches write-back, then checks the register file and data
memory and prints `PASS` / `FAIL` with the expected value.

## Verification

| Testbench | What it covers | Result |
|---|---|---|
| `tb_basic`   | addi/add, sw/lw, load-use stall, taken `beq` with flush, `jal` with flush, `lui`, `auipc`, `jalr` | 13 / 13 pass |
| `tb_hazards` | instructions that can't be safely repeated, distance-3 register read, forwarding after LUI / AUIPC / JAL | 8 / 8 pass |

### Bugs found and fixed during verification

The first testbench passed even though the design had bugs: its program only used
instructions that give the same result when they run twice, so repeated execution
was invisible. A second, targeted testbench exposed three problems:

1. **Wrong next-PC:** sequential fetch used *(PC of the instruction in EX) + 4*
   instead of *PC + 4*, so instructions ran up to 3 times each. It is now a dedicated
   `PC + 4` adder in IF.
2. **Missing register-file write-through:** an instruction reading a register written
   3 instructions earlier got the old value. The read port now bypasses the write data.
3. **Wrong forwarded value for non-ALU results:** EX/MEM forwarding always sent the ALU
   output, which is wrong after LUI, AUIPC, JAL and JALR. It now forwards the value
   selected by the write-back mux.

## Possible next steps

- Byte and halfword loads and stores
- Branch prediction to cut the 2-cycle taken-branch penalty
- Directed tests for every ALU and branch instruction, plus random tests against a
  reference model
- Synthesis and timing on an FPGA board
