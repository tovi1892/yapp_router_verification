# YAPP Router Verification with SystemVerilog and UVM

![SystemVerilog](https://img.shields.io/badge/language-SystemVerilog-1d4ed8)
![UVM](https://img.shields.io/badge/methodology-UVM-7c3aed)
![Simulator](https://img.shields.io/badge/simulator-Cadence%20Xcelium-b91c1c)

A UVM verification environment for a packet router, built **step by step, lab by lab**, as part of the Cadence course *SystemVerilog Accelerated Verification Using UVM*.

It starts with a single data item and ends with a full testbench: several UVCs, a multichannel sequencer, a reference model, a scoreboard, functional coverage and a register model.

**Contents:** [The design](#-the-design-under-test) · [Testbench](#-testbench-architecture) · [Data flow](#-data-flow-and-checking) · [Class hierarchy](#-class-hierarchy) · [Labs](#-lab-by-lab) · [Running](#-how-to-run) · [Known gaps](#-known-gaps-and-next-steps)

---

## 📦 The design under test

**YAPP** (*Yet Another Packet Protocol*) router: packets enter through one input port and are routed to one of three output channels according to the address in the header. Registers are configured through a host bus (**HBUS**).

![YAPP router block diagram](docs/router_overview.svg)

### Packet format and input protocol

![Packet format and input protocol](docs/packet_protocol.svg)

- `in_suspend` is driven by the router. While it is high, the input data must be held.
- Each output channel has its own FIFO. The receiver controls reading with `suspend_x`.
- The router flags a parity error on the `error` signal.

### When is a packet dropped?

| Condition | Related counter |
|---|---|
| Address is 3 (illegal) | `addr3_cnt_reg` |
| Length is greater than `maxpktsize` | `oversized_pkt_cnt_reg` |
| Router disabled (`router_en = 0`) | none |

A packet with bad parity is counted in `parity_err_cnt_reg`.

### Register map (HBUS)

| Address | Name | Access | Description |
|---|---|---|---|
| `0x1000` | `ctrl_reg` | RW | `[5:0]` maximum packet size (reset `0x3F`) |
| `0x1001` | `en_reg` | RW | Router enable and counter enables (reset `0x01`) |
| `0x1004` | `parity_err_cnt_reg` | RO | Bad parity packets |
| `0x1005` | `oversized_pkt_cnt_reg` | RO | Oversized packets |
| `0x1006` | `addr3_cnt_reg` | RO | Packets with address 3 |
| `0x1009` - `0x100B` | `addr0..2_cnt_reg` | RO | Packets per legal address |
| `0x100D` | `mem_size_reg` | RO | Length of the last packet |
| `0x1010` | `yapp_pkt_mem` | RO | 64 bytes, last received packet |
| `0x1100` | `yapp_mem` | RW | 256 bytes |

---

## 🏗 Testbench architecture

The component tree of the final environment (`lab11b_rm_integ`):

```mermaid
flowchart TD
    TEST["uvm_test_top<br/>(selected test)"] --> TB["tb : router_tb"]

    TB --> YAPP["yapp : yapp_env"]
    TB --> CH["chan0, chan1, chan2<br/>channel_env"]
    TB --> HBUS["hbus : hbus_env"]
    TB --> CLK["clock_and_reset"]
    TB --> MC["mcseqr<br/>router_mcsequencer"]
    TB --> MOD["router_mod<br/>router_module_env"]
    TB --> COV["cov<br/>router_coverage"]
    TB -.-> RM["yapp_rm<br/>register model"]

    YAPP --> AG["agent : yapp_tx_agent"]
    AG --> SQR["sequencer"]
    AG --> DRV["driver"]
    AG --> MON["monitor"]

    CH --> RXA["rx_agent<br/>sequencer, driver, monitor"]
    HBUS --> HM["masters[0]<br/>sequencer, driver"]
    HBUS --> BM["bus_monitor"]
    CLK --> CA["agent"]

    MOD --> REF["reference"]
    MOD --> SB["scoreboard"]
```

Two top modules keep hardware and testbench apart:

```mermaid
flowchart LR
    subgraph HW["hw_top (static hardware)"]
        CG["clkgen"] --- IF["interfaces<br/>clk_rst_if, in0, hbus_in,<br/>chan0_in, chan1_in, chan2_in"]
        IF <--> DUT["dut : yapp_router"]
    end
    subgraph SW["tb_top (UVM classes)"]
        RT["run_test()"] --> ENV["test → router_tb → UVCs"]
    end
    ENV <-- "virtual interfaces via uvm_config_db" --> IF
```

---

## 🔄 Data flow and checking

Monitors publish transactions through **TLM analysis ports**. The reference model decides which packets should come out, and the scoreboard compares them with what really came out.

```mermaid
flowchart LR
    YM["YAPP monitor"] -- "yapp_packet" --> REF["router_reference"]
    HM["HBUS monitor"] -- "hbus_transaction<br/>maxpktsize, router_en" --> REF
    REF -- "valid packets" --> SB["router_scoreboard"]
    C0["channel 0 monitor"] -- "channel_packet" --> SB
    C1["channel 1 monitor"] -- "channel_packet" --> SB
    C2["channel 2 monitor"] -- "channel_packet" --> SB
    YM -- "yapp_packet" --> COV["router_coverage"]
    SB --> RES["matches, mismatches,<br/>packets left in queues"]
```

### Inside the scoreboard

```mermaid
flowchart TD
    A["Expected packet from the reference model"] --> B["Clone it"]
    B --> C{"addr"}
    C -- 0 --> Q0["q_chan0"]
    C -- 1 --> Q1["q_chan1"]
    C -- 2 --> Q2["q_chan2"]
    D["Packet observed on channel N"] --> E{"Is q_chanN empty?"}
    E -- yes --> ERR["uvm_error, mismatch++"]
    E -- no --> F["pop_front and comp_equal<br/>addr, length, payload, parity"]
    F -- equal --> OK["match++"]
    F -- different --> ERR
```

### Functional coverage

| Coverpoint | Bins |
|---|---|
| `addr_cp` | 0, 1, 2, 3 (illegal) |
| `len_cp` | 1 · 2-10 · 11-20 · 21-62 · 63 |
| `parity_cp` | good, bad |
| crosses | `addr × length`, `addr × parity` |

### A system-level scenario: `simple_mcseq_test`

The multichannel sequence coordinates the HBUS and YAPP sequencers. The channel UVCs respond on their own.

```mermaid
sequenceDiagram
    participant MC as router_simple_mcseq
    participant H as HBUS sequencer
    participant Y as YAPP sequencer
    participant D as Router
    MC->>H: maxpktsize = 20, router enabled
    MC->>H: read maxpktsize
    MC->>Y: yapp_012_seq twice (6 packets)
    Y->>D: packets to addresses 0, 1, 2
    MC->>H: maxpktsize = 63, router enabled
    MC->>H: read maxpktsize
    MC->>Y: yapp_1_seq six times
    Y->>D: 6 packets to address 1
```

This test overrides the packet type with `short_yapp_packet`, so all payloads are shorter than 15 bytes.

---

## 🧬 Class hierarchy

### Transactions and sequences

```mermaid
classDiagram
    uvm_sequence_item <|-- yapp_packet
    yapp_packet <|-- short_yapp_packet
    uvm_sequence_item <|-- channel_packet
    uvm_sequence_item <|-- hbus_transaction
    uvm_sequence <|-- yapp_base_seq
    yapp_base_seq <|-- yapp_5_packets
    yapp_base_seq <|-- yapp_1_seq
    yapp_base_seq <|-- yapp_012_seq
    yapp_base_seq <|-- yapp_111_seq
    yapp_base_seq <|-- yapp_repeat_addr_seq
    yapp_base_seq <|-- yapp_incr_payload_seq
    yapp_base_seq <|-- yapp_exhaustive_seq
    uvm_sequence <|-- router_simple_mcseq
    class yapp_packet {
        rand addr
        rand length
        rand payload[]
        parity
        rand parity_type
        rand packet_delay
        calc_parity()
        set_parity()
    }
    class short_yapp_packet {
        length less than 15
    }
```

### Components

```mermaid
classDiagram
    uvm_env <|-- router_tb
    uvm_env <|-- yapp_env
    uvm_env <|-- router_module_env
    uvm_agent <|-- yapp_tx_agent
    uvm_driver <|-- yapp_tx_driver
    uvm_monitor <|-- yapp_tx_monitor
    uvm_sequencer <|-- yapp_tx_sequencer
    uvm_sequencer <|-- router_mcsequencer
    uvm_component <|-- router_reference
    uvm_scoreboard <|-- router_scoreboard
    uvm_subscriber <|-- router_coverage
```

### Tests

```mermaid
classDiagram
    direction LR
    uvm_test <|-- base_test
    uvm_test <|-- reg_function_test
    base_test <|-- short_packet_test
    base_test <|-- set_config_test
    base_test <|-- incr_payload_test
    base_test <|-- exhaustive_seq_test
    base_test <|-- yapp_012_test
    base_test <|-- simple_test
    base_test <|-- simple_mcseq_test
    base_test <|-- uvm_reset_test
    base_test <|-- reg_access_test
```

---

## 🧪 Lab by lab

| Folder | What was built | Main concept |
|---|---|---|
| `lab01_data` | `yapp_packet` with constraints and field macros | Data modeling, randomization |
| `lab02_test` | `router_tb` and `base_test` | Test hierarchy, phases |
| `lab03_uvc` | Driver, sequencer, monitor, agent, env | UVC structure |
| `lab04_factory` | `short_yapp_packet`, configuration test | Factory overrides, `uvm_config_db` |
| `lab05_seq` | Sequence library | Nested sequences, objections |
| `lab06_vif` | Interface, `hw_top`, DUT connection | Virtual interfaces |
| `lab07_integ` | HBUS, Channel and Clock/Reset UVCs | UVC integration |
| `lab08_mcseq` | Multichannel sequencer and sequence | System-level stimulus |
| `lab09_sba` | Scoreboard | TLM analysis ports and imps |
| `lab09_sbb` | Reference model and router module env | Module UVC |
| `lab09_sbc` | Currently a copy of `lab09_sbb` | Reserved for TLM exports (optional lab 9C) |
| `lab10_cov` | `router_coverage` | Covergroups and crosses |
| `lab11a_rm_gen` | Register model generated with `reg_verifier` from IP-XACT | UVM RAL generation |
| `lab11b_rm_integ` | RAL integration and register tests (labs 11B, 11C) | Adapter, front door and back door |

### Register tests

| Test | What it does |
|---|---|
| `uvm_reset_test` | Runs the built-in `uvm_reg_hw_reset_seq` to check reset values |
| `reg_access_test` | RW register: write, peek, poke, read. RO register: poke, read, write, peek |
| `reg_function_test` | Sends packets with counters disabled, then enabled, and checks the counters |

---

## 🚀 How to run

**Requirements:** Cadence Xcelium with its UVM library.

```bash
git clone https://github.com/tovi1892/yapp_router_verification.git
cd yapp_router_verification/lab11b_rm_integ/tb

# system-level test with the multichannel sequence
xrun -f run.f +UVM_TESTNAME=simple_mcseq_test

# random seed and coverage collection
xrun -f run.f +UVM_TESTNAME=simple_mcseq_test +SVSEED=random -coverage U

# register tests (back-door access needs -access rwc)
xrun -f run.f +UVM_TESTNAME=uvm_reset_test
xrun -f run.f +UVM_TESTNAME=reg_access_test   -access rwc
xrun -f run.f +UVM_TESTNAME=reg_function_test -access rwc
```

Each earlier lab folder has its own `tb/run.f`.

---

## 📁 Repository structure

```text
yapp_router_verification/
├── router_rtl/          # DUT (provided by the course)
├── yapp/                # YAPP input UVC (built in the labs)
├── channel/             # Output channel UVC (provided)
├── hbus/                # Host bus UVC (provided)
├── clock_and_reset/     # Clock and reset UVC (provided)
├── lab01_data/ ... lab11b_rm_integ/
├── test_install/        # UVM installation check
└── docs/                # README diagrams
```

---

## 🔧 Known gaps and next steps

- [ ] `router_reference`: the `return` for a disabled router is commented out, so such packets are still forwarded to the scoreboard.
- [ ] Coverage: `default_addr` limits `addr` to 0-2, so the illegal address bin and its crosses are never hit. An error-injection sequence is needed.
- [ ] `reg_function_test`: some log messages do not match the values actually checked, and the expected parity error count depends on the random seed.
- [ ] Add TLM export connections in `lab09_sbc`.

---

## 🙏 Credits

The DUT, the course skeleton files and the HBUS, Channel and Clock/Reset UVCs are by **Cadence Design Systems** and belong to their owners. See `COPYRIGHT.TXT`.
