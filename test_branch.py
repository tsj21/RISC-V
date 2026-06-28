#!/usr/bin/env python3
"""Test branch instruction encoding"""

def encode_beq(rs1, rs2, imm):
    """BEQ: B-type, opcode=1100011, funct3=000"""
    opcode = 0b1100011
    funct3 = 0b000
    imm13 = imm & 0x1FFF
    imm_12 = (imm13 >> 12) & 1
    imm_10_5 = (imm13 >> 5) & 0x3F
    imm_4_1 = (imm13 >> 1) & 0xF
    imm_11 = (imm13 >> 11) & 1
    instr = (imm_12 << 31) | (imm_10_5 << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (imm_4_1 << 8) | (imm_11 << 7) | opcode
    return f"{instr:08x}"

def encode_bge(rs1, rs2, imm):
    """BGE: B-type, opcode=1100011, funct3=101"""
    opcode = 0b1100011
    funct3 = 0b101
    imm13 = imm & 0x1FFF
    imm_12 = (imm13 >> 12) & 1
    imm_10_5 = (imm13 >> 5) & 0x3F
    imm_4_1 = (imm13 >> 1) & 0xF
    imm_11 = (imm13 >> 11) & 1
    instr = (imm_12 << 31) | (imm_10_5 << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (imm_4_1 << 8) | (imm_11 << 7) | opcode
    return f"{instr:08x}"

def encode_blt(rs1, rs2, imm):
    """BLT: B-type, opcode=1100011, funct3=100"""
    opcode = 0b1100011
    funct3 = 0b100
    imm13 = imm & 0x1FFF
    imm_12 = (imm13 >> 12) & 1
    imm_10_5 = (imm13 >> 5) & 0x3F
    imm_4_1 = (imm13 >> 1) & 0xF
    imm_11 = (imm13 >> 11) & 1
    instr = (imm_12 << 31) | (imm_10_5 << 25) | (rs2 << 20) | (rs1 << 15) | (funct3 << 12) | (imm_4_1 << 8) | (imm_11 << 7) | opcode
    return f"{instr:08x}"

def encode_jal(rd, imm):
    """JAL: J-type, opcode=1101111"""
    opcode = 0b1101111
    imm21 = imm & 0x1FFFFF
    imm_20 = (imm21 >> 20) & 1
    imm_10_1 = (imm21 >> 1) & 0x3FF
    imm_11 = (imm21 >> 11) & 1
    imm_19_12 = (imm21 >> 12) & 0xFF
    instr = (imm_20 << 31) | (imm_10_1 << 21) | (imm_11 << 20) | (imm_19_12 << 12) | (rd << 7) | opcode
    return f"{instr:08x}"

# Test: offset = -52 (backwards jump of 52 bytes = 13 instructions)
# imm = -26
offset = -52
imm = (offset // 2) & 0x1FFF
print(f"Offset: {offset}, imm: {imm}, hex: {imm:04x}")
print(f"BEQ with imm={imm}: {encode_beq(0, 0, imm)}")

# Let's verify by decoding
def decode_b_imm(instr_hex):
    instr = int(instr_hex, 16)
    imm_12 = (instr >> 31) & 1
    imm_10_5 = (instr >> 25) & 0x3F
    imm_4_1 = (instr >> 8) & 0xF
    imm_11 = (instr >> 7) & 1
    imm = (imm_12 << 12) | (imm_11 << 11) | (imm_10_5 << 5) | (imm_4_1 << 1)
    # Sign extend
    if imm & 0x1000:
        imm = imm - 0x2000
    return imm

beq_hex = encode_beq(0, 0, imm)
print(f"Decoded imm: {decode_b_imm(beq_hex)}")
print(f"Actual byte offset: {decode_b_imm(beq_hex) * 2}")

# Also test JAL
def decode_j_imm(instr_hex):
    instr = int(instr_hex, 16)
    imm_20 = (instr >> 31) & 1
    imm_10_1 = (instr >> 21) & 0x3FF
    imm_11 = (instr >> 20) & 1
    imm_19_12 = (instr >> 12) & 0xFF
    imm = (imm_20 << 20) | (imm_19_12 << 12) | (imm_11 << 11) | (imm_10_1 << 1)
    if imm & 0x100000:
        imm = imm - 0x200000
    return imm

# Test JAL with offset -52
jal_imm = (offset // 2) & 0x1FFFFF
jal_hex = encode_jal(0, jal_imm)
print(f"\nJAL with offset={offset}: {jal_hex}")
print(f"Decoded J imm: {decode_j_imm(jal_hex)}")
print(f"Actual byte offset: {decode_j_imm(jal_hex) * 2}")
