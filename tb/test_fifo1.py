import random
import cocotb
import logging
from cocotb.clock import Clock
from cocotb.log import SimLog
from cocotb.queue import Queue
from cocotb.triggers import RisingEdge, ClockCycles, Timer


class TB:
    def __init__(self, dut, wclk_period=100, rclk_period=41):
        self.dut = dut
        self.sb = Queue(maxsize=0)

        self.log = SimLog("cocotb.tb")
        self.log.setLevel(logging.DEBUG)

        cocotb.start_soon(Clock(dut.wclk, wclk_period, units="ns").start())
        cocotb.start_soon(Clock(dut.rclk, rclk_period, units="ns").start())

        dut.wrst_n.setimmediatevalue(1)
        dut.rrst_n.setimmediatevalue(1)

        dut.winc.setimmediatevalue(0)
        dut.rinc.setimmediatevalue(0)

        dut.wdata.setimmediatevalue(0)

    async def assert_reset(self, rst_n):
        delay_ns = 10
        await Timer(delay_ns, units="ns")
        rst_n.value = 0
        duration_ns = 100
        await Timer(duration_ns, units="ns")
        rst_n.value = 1

    async def init(self):
        cocotb.start_soon(self.assert_reset(self.dut.wrst_n))
        cocotb.start_soon(self.assert_reset(self.dut.rrst_n))

    async def write(self):
        while True:
            await RisingEdge(self.dut.wclk)
            if self.dut.wfull.value == 0:
                self.sb.put_nowait(self.dut.wdata.value)
                await RisingEdge(self.dut.wclk)
                self.dut.wdata.value = (self.dut.wdata.value.integer + 1) % 256
                self.dut.winc.value = 0
                await RisingEdge(self.dut.wclk)
                self.dut.winc.value = 1
            else:
                self.dut.winc.value = 1

            # Wait for pseudorandom time
            delay_cycles = random.randint(0, 5)
            await ClockCycles(self.dut.rclk, delay_cycles)

    async def read(self):
        while True:
            read_cycles = random.randint(0, 9)
            for _ in range(read_cycles):
                await RisingEdge(self.dut.wclk)
                if self.dut.rempty.value == 0:
                    await RisingEdge(self.dut.rclk)
                    self.dut.rinc.value = 0
                    await RisingEdge(self.dut.rclk)
                    self.dut.rinc.value = 1
                else:
                    self.dut.rinc.value = 1

    async def check(self):
        expected = 0
        while True:
            await RisingEdge(self.dut.rclk)
            if self.dut.rrst_n.value == 0:
                expected = 0
            elif self.dut.rinc.value == 0:
                actual = int(await self.sb.get())
                if actual == expected:
                    self.log.info(f"Got FIFO data. rdata={actual}, expected={expected}")
                else:
                    self.log.error(
                        f"Unexpected FIFO data. rdata={actual}, expected={expected}"
                    )
                expected = (expected + 1) % 256


@cocotb.test()
async def test_fifo1(dut):
    """Test for asynchronous fifo"""

    tb = TB(dut)
    await tb.init()

    cocotb.start_soon(tb.read())
    cocotb.start_soon(tb.write())
    cocotb.start_soon(tb.check())

    await Timer(10_000, units="ns")
    print("Done")
