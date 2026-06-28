#!/usr/bin/env python3
"""
RISC-V Assembler - Bubble Sort with proper branch encoding
"""

def encode_addi(rd, rs1, imm):
    opcode = 0b0010011
    funct3 = 0b000
    imm12 = imm & 0xFFF
    instr = (imm12 << 20) | (rs1 << 15) | (funct3 << 12) | (rd << 7) | opcode
    return f"{instr:08x}"

def encode_lw(rd, rs1, imm):
    opcode = 0b0000011
    funct3 = 0b010
    imm12 = imm & 0xFFF
    instr = (imm12 << 20) | (rs1 << 15) | (funct3 << 12) | (rd << 7) | opcode
    return f"{instr:08x}"

def encode_sw(rs2, rs1, imm):
    opcode = 0b0100011
    funct3 = 0b010
    imm12 = imm & 0xFFF
    imm_hi = (imm12 >> 5) & 0x7F
    imm_lo = imm12 & 0x1F
    instr = (imm_hi << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (imm_lo << 7) | opcode
    return f"{instr:08x}"

def encode_slt(rd, rs1, rs2):
    opcode = 0b0110011
    funct3 = 0b010
    funct7 = 0b0000000
    instr = (funct7 << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (rd << 7) | opcode
    return f"{instr:08x}"

def encode_beq(rs2, rs1, byte_offset):
    opcode = 0b1100011
    funct3 = 0b000
    imm13 = (byte_offset >> 1) & 0x1FFF
    imm_12 = (imm13 >> 12) & 1
    imm_11 = (imm13 >> 11) & 1
    imm_10_5 = (imm13 >> 5) & 0x3F
    imm_4_1 = imm13 & 0xF
    instr = (imm_12 << 31) | (imm_10_5 << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (imm_4_1 << 8) | (imm_11 << 7) | opcode
    return f"{instr:08x}"

def encode_jal(rd, byte_offset):
    opcode = 0b1101111
    imm = byte_offset & 0x1FFFFF
    imm_20 = (imm >> 20) & 1
    imm_10_1 = (imm >> 1) & 0x3FF
    imm_11 = (imm >> 11) & 1
    imm_19_12 = (imm >> 12) & 0xFF
    instr = (imm_20 << 31) | (imm_10_1 << 21) | (imm_11 << 20) | (imm_19_12 << 12) | (rd << 7) | opcode
    return f"{instr:08x}"

instructions = []

# x2 = 0x20
instructions.append(encode_addi(2, 0, 0x20))
# arr = [25, 5, 20, 10, 15]
instructions.append(encode_addi(1, 0, 25)); instructions.append(encode_sw(1, 2, 0))
instructions.append(encode_addi(1, 0, 5));  instructions.append(encode_sw(1, 2, 4))
instructions.append(encode_addi(1, 0, 20)); instructions.append(encode_sw(1, 2, 8))
instructions.append(encode_addi(1, 0, 10)); instructions.append(encode_sw(1, 2, 12))
instructions.append(encode_addi(1, 0, 15)); instructions.append(encode_sw(1, 2, 16))

def add_compare_swap(j):
    offset = j * 4
    instructions.append(encode_lw(6, 2, offset))
    instructions.append(encode_lw(7, 2, offset + 4))
    instructions.append(encode_slt(8, 7, 6))
    # Add 5 NOPs for pipeline hazard (slt WB completes before BEQ ID reads)
    instructions.append("00000013")  # NOP 1
    instructions.append("00000013")  # NOP 2
    instructions.append("00000013")  # NOP 3
    instructions.append("00000013")  # NOP 4
    instructions.append("00000013")  # NOP 5
    noswap_idx = len(instructions)
    instructions.append("NOSWAP_BEQ")
    instructions.append(encode_sw(7, 2, offset))
    instructions.append(encode_sw(6, 2, offset + 4))
    next_label = len(instructions)
    offset_bytes = (next_label - noswap_idx) * 4
    instructions[noswap_idx] = encode_beq(8, 0, offset_bytes)

# Pass 1
add_compare_swap(0); add_compare_swap(1); add_compare_swap(2); add_compare_swap(3)
# Pass 2
add_compare_swap(0); add_compare_swap(1); add_compare_swap(2)
# Pass 3
add_compare_swap(0); add_compare_swap(1)
# Pass 4
add_compare_swap(0)

# Infinite loop
instructions.append(encode_jal(0, 0))

print("=== Bubble Sort Program ===")
for i, instr in enumerate(instructions):
    print(f"{i:2d}: {instr}")

with open("riscv_sidascsorting_sim.dat", "w") as f:
    for instr in instructions:
        f.write(instr + "\n")

print(f"\nTotal: {len(instructions)} instructions")
