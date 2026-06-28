#!/usr/bin/env python3

import subprocess
import os

SRCS = [
    "alu.v",
    "regfile.v",
    "ext.v",
    "ctrl.v",
    "hazard_unit.v",
    "if_stage.v",
    "imem.v",
    "dmem.v",
    "mem_stage.v",
    "wb_stage.v",
    "cpu_top.v",
    "cpu_tb.v"
]

def run():
    cmd = ["iverilog", "-I", ".", "-s", "cpu_tb", "-o", "cpu_tb.out"] + SRCS
    print("Running:", " ".join(cmd))
    subprocess.run(cmd, check=True)
    
    cmd = ["vvp", "cpu_tb.out"]
    print("Running:", " ".join(cmd))
    subprocess.run(cmd, check=True)

if __name__ == "__main__":
    run()
