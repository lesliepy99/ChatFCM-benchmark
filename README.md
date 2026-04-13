# ChatFCM Benchmark

A benchmark for evaluating LLM-generated functional coverage models (FCMs) derived from DRAM protocol specifications.

## Overview

This benchmark is constructed from the JEDEC specifications of [DDR5](https://www.jedec.org/standards-documents/docs/jesd79-5d) and [LPDDR5](https://www.jedec.org/standards-documents/docs/jesd209-5c) — two widely adopted DRAM protocols with complex verification requirements. Specification chunks are drawn from chapters covering:

- Initialization and training flow
- Mode register configuration
- Command protocol
- Functionality
- Timing constraints

These chapters contain the constraints that verification engineers routinely target when writing coverage models in practice.

## Benchmark Structure

Each benchmark instance is a tuple **(c, E, {(d_i, t_i, m_i, p_i)})**, where:

| Field | Description |
|---|---|
| `c` | A specification chunk (natural language text from the JEDEC spec) |
| `E` | List of associated entity IRs (signals, commands, mode registers, etc.) |
| `d_i` | Natural-language description of the checkpoint |
| `t_i` | Constraint type |
| `m_i` | Golden coverage model (SystemVerilog) |
| `p_i` | Test patterns used to validate functional correctness |

A single chunk may yield multiple checkpoints.

### Constraint Types

Checkpoints are classified into four types:

| Type | Description |
|---|---|
| **temporal** | Ordering or timing-interval requirements between signals |
| **implication** | A behavior that must hold when a condition is satisfied |
| **enumeration** | A signal's value must belong to a defined legal set |
| **exclusion** | Certain signal combinations or value assignments are prohibited |

### Statistics

| Protocol | Checkpoints |
|---|---|
| DDR5 | 35 |
| LPDDR5 | 52 |
| **Total** | **87** |

## Repository Layout

```
.
├── data/
│   ├── ddr5/
│   │   ├── spec_chunks/       # Specification chunks (chunk_N.json)
│   │   └── entities/          # Entity IRs by category
│   │       ├── entities_signal.json
│   │       ├── entities_command.json
│   │       ├── entities_mode.json
│   │       ├── entities_mode_register.json
│   │       ├── entities_parameter.json
│   │       └── entities_protocol_field.json
│   └── lpddr5/
│       ├── spec_chunks/
│       └── entities/
└── tb/
    ├── ddr5/
    │   └── pattern/           # One directory per checkpoint (chunk_N_point_M/)
    │       └── <checkpoint>/
    │           ├── tb.sv      # SystemVerilog testbench with stimulus patterns
    │           └── rundir/
    └── lpddr5/
        └── pattern/
```

### spec_chunks format

Each `chunk_N.json` contains:

```json
{
  "spec": "<raw specification text>",
  "entities": [{ "name": "...", "entity_type": "..." }],
  "page": 82,
  "checkpoints": [
    { "checkpoint": "<natural language description>", "relation_type": "<type>" }
  ],
  "relevant_chunks": { "<key>": "<supporting spec text>" }
}
```

### Testbench format

Each checkpoint directory under `tb/<protocol>/pattern/chunk_N_point_M/` contains a `tb.sv` that instantiates the golden coverage model as a DUT and drives stimulus patterns covering both legal and illegal cases.

## Sources

- DDR5 specification: JEDEC JESD79-5D — https://www.jedec.org/standards-documents/docs/jesd79-5d
- LPDDR5 specification: JEDEC JESD209-5C — https://www.jedec.org/standards-documents/docs/jesd209-5c
