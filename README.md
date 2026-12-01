# JOSDC 2024 | MIPS CPU Design

**Single-Cycle Processor · Five-Stage Pipelined Processor · Hardware–Software Co-Design**

![Verilog](https://img.shields.io/badge/HDL-Verilog-00599C)
![Architecture](https://img.shields.io/badge/ISA-MIPS--based-315A93)
![Quartus](https://img.shields.io/badge/EDA-Quartus-0071C5)
![Questa](https://img.shields.io/badge/Simulation-Questa-00875A)
![Competition](https://img.shields.io/badge/JoSDC%202024-Top%2010-gold)

A computer engineering team project developed for the **Jordan National Semiconductor Design Competition (JoSDC'24)**. The project explores the design, implementation and functional verification of two MIPS-based processor architectures in Verilog, progressing from a single-cycle datapath to a five-stage pipeline with dependency management and dynamic branch prediction.

**Competition achievement:** Top 10 in Jordan (team-reported).  
**Team:** The Chip Champs — Computer Engineering, University of Jordan.

[Development report (PDF)](Development%20Phase%20Report.pdf) · [Architecture](#processor-architectures) · [Verification and results](#verification-and-results) · [Getting started](#getting-started)

## Project objectives

- Design a functional single-cycle processor supporting a selected MIPS-based instruction set.
- Develop a five-stage pipelined processor with overlapping instruction execution.
- Resolve data and control hazards using forwarding, stalls and pipeline flushing.
- Implement dynamic branch prediction using a branch history table and branch target buffer.
- Bridge software and hardware with assembly-to-machine-code translation and experimental instruction scheduling.
- Verify instruction execution, register values, memory operations and control flow through simulation benchmarks.

## Technology stack

| Technology     | Role                                                                     |
| -------------- | ------------------------------------------------------------------------ |
| Verilog HDL    | RTL modules, datapaths, control logic and testbenches                    |
| MIPS-based ISA | 32-bit instruction encoding and register-based architecture              |
| Quartus Prime  | Hardware design projects and compilation workflow                        |
| Questa         | RTL simulation and waveform inspection                                   |
| Java           | Assembler and experimental instruction scheduler described in the report |

## Processor architectures

### 1. Single-cycle CPU

The baseline processor completes an instruction within one clock cycle. Its datapath includes a program counter, instruction memory, a register file of 32 32-bit registers, an arithmetic logic unit (ALU), data memory and a control unit. Multiplexers select operands, destination registers, write-back values and the next program counter.

```mermaid
flowchart LR
    PC[Program Counter] --> IM[Instruction Memory]
    IM --> RF[Register File]
    IM --> CU[Control Unit]
    IM --> EXT[Immediate / Shift Extension]
    RF --> ALU[ALU]
    EXT --> ALU
    ALU --> DM[Data Memory]
    ALU --> WB[Write-back MUX]
    DM --> WB
    WB --> RF
    CU -. Control signals .-> ALU
    CU -. Control signals .-> DM
    CU -. Control signals .-> WB
    ALU --> NEXT[Next-PC Logic]
    IM --> NEXT
    NEXT --> PC
```

_Simplified conceptual datapath. The full design appears in Figure 3.10 of the development report (printed p. 23)._

Key implementation details:

- R-type, I-type and J-type instruction decoding and dedicated control signals.
- Separate instruction and data memories and a word-addressed program counter (`PC + 1` for sequential execution in this design).
- Sign extension for appropriate immediate operands and zero extension for shift amounts.
- Separate equality and inequality branch conditions for `BEQ` and `BNE`.
- Support for jumps and function-call control flow through `J`, `JAL` and `JR`, including return-address handling using register `$31`.

### 2. Five-stage pipelined CPU

The pipelined implementation separates instruction processing into five stages so that multiple instructions can be in flight concurrently.

```mermaid
flowchart LR
    IF[IF: Fetch] --> R1[IF/ID]
    R1 --> ID[ID: Decode]
    ID --> R2[ID/EX]
    R2 --> EX[EX: Execute]
    EX --> R3[EX/MEM]
    R3 --> MEM[MEM: Memory]
    MEM --> R4[MEM/WB]
    R4 --> WB[WB: Write-back]
    MEM -. Forwarding .-> EX
    WB -. Forwarding .-> EX
    WB -. Register update .-> ID
    HD[Hazard Detection] -. Stall .-> IF
    HD -. Bubble .-> R2
    BP[Branch Predictor] -. Predicted next PC .-> IF
    ID -. Branch resolution .-> BP
```

_Simplified pipeline overview; not a complete wiring diagram. See Figure 3.55 (printed p. 58) for the integrated datapath._

| Stage                   | Responsibility                                                                              |
| ----------------------- | ------------------------------------------------------------------------------------------- |
| IF — Instruction Fetch  | Fetch an instruction and select the next program counter                                    |
| ID — Instruction Decode | Decode instructions, read registers, generate control signals and resolve branch conditions |
| EX — Execute            | Perform ALU operations and calculate memory addresses                                       |
| MEM — Memory Access     | Read or write data memory when required                                                     |
| WB — Write-back         | Commit instruction results to the register file                                             |

### Pipeline hazard management

| Mechanism         | Implementation purpose                                                                                                              |
| ----------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| Hazard detection  | Identify instruction dependencies that cannot be resolved by forwarding alone                                                       |
| Data forwarding   | Bypass pending register results to dependent instructions, including ALU operands, branch comparisons and store data where required |
| Pipeline stalls   | Hold fetch/decode state and insert a bubble when an operand is not yet available                                                    |
| Pipeline flushing | Discard incorrectly fetched instructions and redirect execution after control-flow changes                                          |
| Branch prediction | Predict branch direction and target to reduce control-flow penalties                                                                |

For example, a dependent instruction immediately following `LW` may require a stall because the loaded value is not available until the memory stage. The forwarding unit can then supply the result when it becomes available.

### Dynamic branch prediction

The branch predictor described in the report uses:

- A **Branch History Table (BHT)** with four two-bit prediction states: strongly not taken, weakly not taken, weakly taken and strongly taken.
- A **Branch Target Buffer (BTB)** to store predicted target addresses and validity information.
- Initial BHT entries set to weakly not taken and BTB entries marked invalid.
- Prediction verification in the decode stage, with updates deferred during stalls and incorrect paths flushed.

See report §3.2, particularly printed pp. 52–58, for the prediction and recovery logic.

## Instruction set

Representative operations documented in the design and benchmark tables:

| Category                      | Instructions                            |
| ----------------------------- | --------------------------------------- |
| Register arithmetic and logic | `ADD`, `SUB`, `AND`, `OR`, `XOR`, `NOR` |
| Comparisons and shifts        | `SLT`, `SGT`, `SLL`, `SRL`              |
| Immediate operations          | `ADDI`, `ANDI`, `ORI`, `XORI`, `SLTI`   |
| Memory access                 | `LW`, `SW`                              |
| Conditional branches          | `BEQ`, `BNE`                            |
| Jumps and subroutines         | `J`, `JAL`, `JR`                        |

> This is a competition-specific MIPS-based subset, not a claim of full standard MIPS compatibility. The report documents custom encodings and simplified addressing conventions; use the project's own control logic and benchmark encodings when loading programs.

## Hardware–software integration

The development report describes two Java-based utilities in addition to the RTL designs:

| Utility                                                 | Purpose                                                                                  |
| ------------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| Assembler                                               | Parses assembly instructions and labels and generates binary or hexadecimal machine code |
| Instruction scheduler (called a compiler in the report) | Experimentally reorders independent instructions to reduce selected pipeline stalls      |

The scheduler targets dependencies involving loads, arithmetic operations, conditional branches and register jumps. It is an experimental optimization, not a general-purpose compiler or a fully verified optimizer.

These tools are documented in the PDF (printed pp. 64–77). Standalone Java source files have not been verified in the current repository snapshot.

## Verification and results

The report presents **14 numbered functional benchmark scenarios**, with assembly instructions, machine-code encodings, expected results and simulation waveforms. The first six compare both architectures; benchmarks 7–8 focus on the single-cycle design, and 9–14 focus on the pipeline.

### Comparative benchmark results

| Benchmark | Workload                        | Single-cycle (cycles) | Pipeline (cycles) |
| --------- | ------------------------------- | --------------------: | ----------------: |
| 1         | Data manipulation               |                    14 |                14 |
| 2         | Control flow                    |                    13 |                19 |
| 3         | Sum of numbers                  |                    44 |                60 |
| 4         | Binary search                   |                    33 |                51 |
| 5         | Minimum and maximum in an array |                    96 |               144 |
| 6         | Insertion sort                  |                   249 |               307 |

_Cycle counts transcribed from the report, §4.1 (printed pp. 79–93). These are reported simulation results, not independently reproduced measurements._

### Interpreting the results

The pipeline can overlap instructions and may operate with a shorter clock period than the single-cycle design. However, the reported workloads generally require more pipeline cycles due to filling/draining, stalls and control hazards. Cycle count alone does not establish elapsed-time speedup.

```text
Execution time = Clock cycles × Clock period
Speedup = Single-cycle execution time / Pipeline execution time
```

For a quantitative speed comparison, both designs would need measured clock periods or timing-analysis results under comparable conditions. No verified MHz, hardware speedup, FPGA resource utilization or power-consumption figures are claimed here.

### Debugging and validation highlights

- Fixed incorrect shift-amount extension by using zero extension.
- Corrected branch-not-equal control logic and next-PC selection.
- Addressed return-address timing for `JAL`.
- Tested load-use dependencies, forwarded operands, stalls and branch/jump recovery.
- Examined register and data-memory outputs using simulation waveforms.

See the full report for before/after waveforms and benchmark-specific expected values.

## Repository structure

```text
JOSDC-CPU-Design/
├── SDC24_QP_SingleCycle_baseline/   # Single-cycle RTL and Quartus project files
├── SDC24_QP_Pipeline_baseline/      # Pipelined RTL and Quartus project files
├── Development Phase Report.pdf   # Full technical report
├── .gitignore                     # Excluded generated and temporary files
└── README.md
```

The CPU folders contain hardware modules, project configuration and simulation-related files. Generated compilation databases, backups and temporary waveforms are excluded where possible to keep version control focused on source and reproducible project inputs.

## Getting started

### Prerequisites

- Git
- Quartus Prime compatible with the project configuration
- Questa or a compatible Verilog simulator

### Clone

```bash
git clone https://github.com/Qusai62/JOSDC-CPU-Design.git
cd JOSDC-CPU-Design
```

Repository access is required if it is private.

### Open and simulate a processor

1. Open Quartus Prime and select **File → Open Project**.
2. Open the appropriate `.qpf` project file in either CPU directory.
3. Verify the selected project revision, target device, top-level entity and referenced source files in the project configuration.
4. Compile the design and resolve any missing tool-generated files or machine-specific paths.
5. Configure Questa using the project's testbench and simulation settings. Load the machine-code program for the desired benchmark into instruction memory as required by the design.
6. Run the simulation and inspect program-counter values, registers, data memory and pipeline-control signals against the expected results in the report.

These are general reproduction steps, not a tested automated build script. Exact tool versions, simulator commands and the post-cleanup compilation status have not been independently verified. Do not assume the two designs use identical branch-offset encodings; consult the benchmark tables.

## Documentation

The [Development Phase Report](Development%20Phase%20Report.pdf) is the primary technical reference.

| Report section                       | Printed pages |
| ------------------------------------ | ------------- |
| Introduction and objectives          | 10–11         |
| MIPS reference architecture          | 12–16         |
| Single-cycle design                  | 17–30         |
| Pipeline design and integration      | 31–63         |
| Java assembler                       | 64–71         |
| Experimental compiler / scheduler    | 72–77         |
| Evaluation and functional benchmarks | 78–103        |
| Conclusion and future work           | 104–105       |

## Future work

- Validate the designs on physical FPGA hardware.
- Measure timing, maximum clock frequency and resource utilization for both architectures.
- Extend the supported instruction set and explore cache integration.
- Improve and verify instruction scheduling across control-flow and memory dependencies.
- Add reproducible simulation scripts and automated regression checks.
- Evaluate further pipeline optimizations and standardized benchmarks.

## Attribution and usage

Developed for the Jordan National Semiconductor Design Competition (JoSDC'24). Competition-provided baseline materials and third-party components may be subject to their original terms. No open-source license is asserted for those materials. Obtain the appropriate permissions before public redistribution.
