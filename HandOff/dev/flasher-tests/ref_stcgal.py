"""Run stcgal's real STC12 code against a byte-level fake MCU; dump what the host sends."""
import sys, os, json, struct, yaml
sys.path.insert(0, os.environ.get("STCGAL_SRC", "stcgal_src"))   # git clone https://github.com/grigorig/stcgal
import stcgal.protocols as P
import stcgal.frontend as F
from unittest import mock

trace = {"responses": json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "trace.json")))}
hexfile = sys.argv[1]; out = sys.argv[2]

def frame(payload):
    p = bytes([0x46, 0xB9, 0x68]) + struct.pack(">H", len(payload) + 6) + bytes(payload)
    p += struct.pack(">H", sum(p[2:]) & 0xFFFF) + b"\x16"
    return p

class FakeMCU:
    def __init__(self):
        self.resp = list(trace["responses"]); self.rx = bytearray(); self.inbuf = bytearray()
        self.baudrate = 0; self.parity = None; self.timeout = 1; self.interCharTimeout = 1
        self.log = []; self.synced = False; self.blk = 0
    def write(self, data):
        data = bytes(data)
        if not self.synced:
            if data == b"\x7f":
                self.synced = True; self.inbuf += frame(self.resp.pop(0)); return
        self.rx += data
        while True:   # complete host packet?
            if len(self.rx) < 5: return
            assert self.rx[:3] == b"\x46\xb9\x6a", self.rx[:8]
            n = struct.unpack(">H", self.rx[3:5])[0] + 2
            if len(self.rx) < n: return
            pkt = bytes(self.rx[:n]); del self.rx[:n]
            self.log.append({"baud": self.baudrate, "parity": self.parity, "bytes": list(pkt)})
            if pkt[5] == 0x00 and len(self.resp) > 2 and self.resp[0][0] == 0x00 and len(pkt) > 100:
                r = self.resp.pop(0) if self.blk < 4 else [0, 0]   # keep [0,0] answers for extra blocks
                if self.blk >= 4: self.resp.insert(0, r) if False else None
                self.blk += 1
            elif pkt[5] == 0x00 and len(pkt) > 100:
                r = [0, 0]; self.blk += 1
            else:
                r = self.resp.pop(0)
            self.pending = (frame(r), pkt[5])
            self.inbuf += self.pending[0]
    def flush(self): pass
    def flushInput(self): self.inbuf.clear()
    def inWaiting(self): return len(self.inbuf)
    def read(self, n):
        d = bytes(self.inbuf[:n]); del self.inbuf[:n]; return d
    def close(self): pass

fake = FakeMCU()
# the trace has exactly 4 block answers; extra blocks get [0,0] answers before the finish packet
blocks_in_trace = 4
class Fake2(FakeMCU):
    def write(self, data):
        data = bytes(data)
        if not self.synced and data == b"\x7f":
            self.synced = True; self.inbuf += frame(self.resp.pop(0)); return
        self.rx += data
        while len(self.rx) >= 5:
            n = struct.unpack(">H", self.rx[3:5])[0] + 2
            if len(self.rx) < n: return
            pkt = bytes(self.rx[:n]); del self.rx[:n]
            self.log.append({"baud": self.baudrate, "parity": self.parity, "bytes": list(pkt)})
            if pkt[5] == 0x00 and len(pkt) > 100:          # program block
                r = self.resp.pop(0) if self.blk < blocks_in_trace else [0x00, 0x00]
                self.blk += 1
            elif pkt[5] == 0x82:                            # reset, no answer
                continue
            else:
                r = self.resp.pop(0)
            self.inbuf += frame(r)

fake = Fake2()
with mock.patch("stcgal.protocols.serial.Serial", return_value=fake), mock.patch("stcgal.protocols.time.sleep"):
    sys.argv = ["stcgal", "-P", "stc12", "-p", "X", hexfile]
    opts = F.argparse.ArgumentParser  # unused
    from stcgal.frontend import cli
    try:
        cli()
    except SystemExit as e:
        pass
json.dump(fake.log, open(out, "w"))
print("packets", len(fake.log), "blocks", fake.blk)
