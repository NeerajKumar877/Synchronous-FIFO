# Synchronous FIFO Design and Verification

A parameterized **Synchronous FIFO (First-In, First-Out)** implemented using Verilog HDL. The design provides temporary data storage with independent read and write control, status flags, and occupancy tracking.

The project includes RTL implementation, a self-checking testbench, and simulation waveform generation using Icarus Verilog.

## 1. Project Overview

A FIFO stores data in the order it is received. The first data written is the first data read.

The FIFO supports:
- 8-bit data storage.
- 16 memory locations.
- Independent read and write enable signals.
- Full and empty status detection.
- Read and write pointer management.
- Pointer wraparound.
- Simultaneous read and write operations.
- Protection against writes when full and reads when empty.

## 2. Design Specifications

| Parameter | Configuration |
|---|---|
| FIFO type | Synchronous FIFO |
| Data width | 8 bits |
| FIFO depth | 16 entries |
| Total capacity | 128 bits |
| Read pointer | 4 bits |
| Write pointer | 4 bits |
| Reset | Active-high synchronous |
| Status flags | Full and Empty |
| Occupancy output | Count |

## 3. Architecture

The FIFO consists of memory storage, read and write pointers, control logic, and an occupancy counter.

```mermaid
flowchart TD
    A["Write Interface<br/>wr_en, data_in"] --> B["Write Control Logic"]
    B --> C["Write Pointer"]
    C --> D["FIFO Memory<br/>16 x 8 bits"]

    D --> E["Read Control Logic"]
    F["Read Interface<br/>rd_en"] --> E
    E --> G["Read Pointer"]
    E --> H["data_out"]

    I["Occupancy Counter"] --> J["Full / Empty Detection"]
    B --> I
    E --> I

    J --> K["full"]
    J --> L["empty"]

    M["Clock and Reset"] --> B
    M --> E
    M --> I
```

### Main Components

**1. FIFO Memory**
- Stores 16 entries of 8-bit data.
- Data is written using the write pointer.
- Data is read using the read pointer.

**2. Write Pointer**
- Tracks the memory location for the next write.
- Increments after an accepted write.
- Wraps around to zero after reaching the last memory location.

**3. Read Pointer**
- Tracks the memory location for the next read.
- Increments after an accepted read.
- Wraps around to zero after reaching the last memory location.

**4. Control Logic**
- Accepts write requests when the FIFO is not full.
- Accepts read requests when the FIFO is not empty.
- Prevents invalid read and write operations.

**5. Occupancy Counter**
- Tracks the number of stored entries.
- Increments after a write-only operation.
- Decrements after a read-only operation.
- Remains unchanged when both operations are accepted or both are rejected.

**6. Status Flags**
- `full`: Indicates that all memory locations are occupied.
- `empty`: Indicates that no data is available to read.

## 4. Signal Interface

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | System clock |
| `rst` | Input | Active-high synchronous reset |
| `wr_en` | Input | Write enable |
| `rd_en` | Input | Read enable |
| `data_in[7:0]` | Input | Input data |
| `data_out[7:0]` | Output | Output data |
| `full` | Output | FIFO full indicator |
| `empty` | Output | FIFO empty indicator |
| `count` | Output | Current FIFO occupancy |

## 5. Project Structure

```text
Synchronous_FIFO/
│
├── rtl/
│   └── sync_fifo.v
│
├── tb/
│   └── tb_sync_fifo.v
│
├── README.md
└── .gitignore
```

## 6. Verification and Test Results

A Verilog testbench verifies FIFO functionality through multiple test scenarios.

| Test | Description | Result |
|---|---|---|
| 1 | Normal write and read operations | PASS |
| 2 | FIFO full detection | PASS |
| 3 | Reading all stored entries | PASS |
| 4 | Read protection when FIFO is empty | PASS |
| 5 | Read/write pointer wraparound | PASS |
| 6 | Simultaneous read and write | PASS |

Additional checks:
- Write requests are blocked when the FIFO is full.
- Read requests are blocked when the FIFO is empty.
- Output data holds its previous value when an empty FIFO read is rejected.
- Occupancy is checked after simultaneous operations.

**Simulation result: All six test categories passed.**

## 7. Tools Used

- Verilog HDL
- Icarus Verilog – RTL compilation and simulation
- GTKWave – waveform viewing
- Visual Studio Code – code editing

## 8. Running the Simulation

Compile the RTL and testbench:

```bash
iverilog -Wall -o fifo_sim rtl/sync_fifo.v tb/tb_sync_fifo.v
```

Run the simulation:

```bash
vvp fifo_sim
```

View the generated waveform:

```bash
gtkwave fifo_waveform.vcd
```

## 9. Learning Outcomes

- FIFO architecture and memory organization.
- Read and write pointer implementation.
- Full and empty condition detection.
- Pointer wraparound logic.
- Occupancy counter design.
- Simultaneous read/write handling.
- RTL simulation and testbench-based verification.

---

**Note:** This is an educational RTL design verified through simulation using Icarus Verilog. FPGA implementation, synthesis, and hardware validation have not been performed.
