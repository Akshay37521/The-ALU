=> 8-bit ALU Verification Project

=>Overview

SystemVerilog-based verification environment for an 8-bit ALU using directed testing, constrained random verification, functional coverage, monitor-driver synchronization, scoreboard checking, and coverage analysis.

The project verifies arithmetic, logical, and shift operations with both directed and randomized verification approaches.



=> Features

a) Directed Verification
- TC001 – TC020 testcases
- Total directed executions: 21
- Arithmetic, logical, shift, edge and X-state validation

b) Random Verification Phases

| Phase | Type | Transactions |

| RAND-001 | Fully Random | 10,000 |
| RAND-002 | Edge Weighted | 5,000 |
| RAND-003 | Opcode Targeted | 8,000 |
| RAND-004 | Flag Hunting | 2,000 |
| RAND-005 | Same Operand | 1,000 |
| RAND-006 | Sequential Pair Verification | 1,000 |

Total randomized transactions verified: **27,000+**



c) Operations Verified

- ADD
- SUB
- AND
- OR
- XOR
- NOT
- SHL
- SHR

Verified flags:

- Zero
- Carry
- Overflow
- Negative



d) Verification Components

- Interface
- Transaction Classes
- Generator
- Driver
- Monitor
- Scoreboard
- Functional Coverage Model
- Directed Tests
- Constrained Random Tests



e) Functional Coverage

Coverage model includes:

- cp_opcode
- cp_a_range
- cp_b_range
- cp_shift
- cp_zero
- cp_carry
- cp_overflow
- cp_negative
- cx_op_a (Cross Coverage)

Target Coverage: **>= 90%**

f) Results

Directed Testing:

- Pass: 21
- Fail: 0

Random Verification:

- Total transactions: 27,000+
- Scoreboard checking enabled
- Functional coverage collected



g) Debug Highlights

Major issues resolved during development:

- Driver-monitor synchronization mismatch
- Clocking block timing issues
- Invalid monitor startup sampling
- Directed phase alignment issues
- Mailbox synchronization handling

Detailed debug process available in:


h) Tools Used

- SystemVerilog
- EDA Playground
- Questa Sim
- Git
- GitHub



i) Future Work

- APB Protocol Verification
- Protocol-level Verification Environment
- Python-based DV Automation
