# Gertrude
Gertrude is a TTL-based computer with no CPU.
### Why "Gertrude"?
Most people think "Gertrude" is an ugly name. Since this computer is slow, expensive, and just overall a very inefficient design, I thought the name was perfect for it.

## Overview of registers
### A register (accumulator)
The accumulator is an 8-bit register comprised of two 74LS173s. A 74LS245 buffer IC is used to connect the accumulator output to the bus. The accumulator is where the result of most ALU operations are stored.
### B register (operand)
The B register is an 8-bit register comprised of two 74LS173s. A 74LS245 buffer IC is used to connect the B register output to the bus. This register is mostly used to store an operand for use with an ALU operation.
### Sum register
The sum register is an 8-bit read-only register. More information about this register can be found in the section about the ALU.
