import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, ClockCycles

async def reset(dut):
    """Apply reset for a few cycles"""
    dut.reset.value = 1
    await ClockCycles(dut.clk, 5)
    dut.reset.value = 0
    await RisingEdge(dut.clk)

def safe_int(sig, default=0):
    """Convert signal to int safely, return default if 'x' or 'z' present."""
    try:
        return int(sig.value)
    except (ValueError, TypeError):
        return default

@cocotb.test()
async def test_riscv_single_cycle(dut):
    """Testbench for RISC-V single-cycle processor"""

    # Start 10ns clock
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())

    # Apply reset
    await reset(dut)

    prev_pc = safe_int(dut.pc_top)

    cocotb.log.info("Cycle | PC   | Instruction | RD1 | RD2 | ScrB | ALUResult| last_result")

    # Run 10 cycles (adjust as needed)
    for cycle in range(10):
        await ClockCycles(dut.clk, 1)

        pc  = safe_int(dut.pc_top)
        instr = safe_int(dut.Instruction)
        rd1 = safe_int(dut.RD1_top)
        immEx = safe_int(dut.ImmExt_top)
        rd2 = safe_int(dut.RD2_top)
        scrB = safe_int(dut.ScrB_top)
        alu_result = safe_int(dut.ALUResult_top)
        # last_res = safe_int(dut.WD_top)
            # Wait 1 extra cycle for load instructions
        # opcode = instr & 0x7F
        # if opcode == 0x03:
        #     await ClockCycles(dut.clk, 1)
    
        last_res = safe_int(dut.WD_top)

        cocotb.log.info(
            f"{cycle:02d}    | {pc:3d} | 0x{instr:08x} | {rd1:3d} | {rd2:3d} |    {scrB:3d} | {alu_result:3d} |              {last_res:3d}"
        )

        # Basic PC check
        assert (pc == prev_pc + 4) or (instr == 0), \
            f"PC not incrementing correctly: {pc} vs {prev_pc + 4}"

        prev_pc = pc

    cocotb.log.info("Simulation finished successfully.")
