#!/usr/bin/env python3
"""Pack/decode Canon EOS EventProc (EvProc) requests and print the PTP/USB containers. No USB I/O.

Usage:
  python3 5d-mark-iii/canon_evproc.py pack "FA_GetProperty 0x1000008 0"
  python3 5d-mark-iii/canon_evproc.py ptp  "FA_GetProperty 0x1000008 0" [--txid 5] [--no-return]
  python3 5d-mark-iii/canon_evproc.py decode <hex>
  python3 5d-mark-iii/canon_evproc.py --selftest

Wire format (from petabyt/mlinstall src/canon.c, canon_evproc_pack):
  name\\0 | u32 nargs | nargs x {u32 type,number,p3,p4,size} | u32 nstr | nstr x {u32 0, str\\0}
  type 2 = int (value in `number`), type 4 = string (size = len+1, text in the footer).
Ops: 0x9052 ExecuteEventProc (params: 0=async, 1=expect_return; data phase = packed request),
     0x9053 GetEventProcReturnData (params 0,0,1). Log: ./tmp/logs/canon_evproc.log
"""
import argparse
import re
import struct
import sys
from pathlib import Path

from _repo import LOGS

LOG = LOGS / "canon_evproc.log"
OP_EXEC, OP_RET = 0x9052, 0x9053
T_INT, T_STR = 2, 4


def tokenize(s: str):
    """Mirror of lex_evproc_command: bare word, 0x.. hex, decimal, or 'quoted'."""
    toks = []
    for m in re.finditer(r"'([^']*)'|(0[xX][0-9a-fA-F]+)|(\d+)|([A-Za-z_][A-Za-z0-9_]*)", s):
        q, hx, dec, word = m.groups()
        if q is not None:
            toks.append(("str", q))
        elif hx:
            toks.append(("int", int(hx, 16)))
        elif dec:
            toks.append(("int", int(dec)))
        else:
            toks.append(("text", word))
    return toks


def pack(request: str) -> bytes:
    toks = tokenize(request)
    if not toks or toks[0][0] != "text":
        raise ValueError("first token must be the EvProc name")
    out = toks[0][1].encode() + b"\0"
    args = toks[1:]
    out += struct.pack("<I", len(args))
    footer = []
    for kind, val in args:
        if kind == "int":
            out += struct.pack("<5I", T_INT, val & 0xFFFFFFFF, 0, 0, 0)
        elif kind == "str":
            out += struct.pack("<5I", T_STR, 0, 0, 0, len(val) + 1)
            footer.append(val)
        else:
            raise ValueError("bare words after the name are not allowed; quote strings")
    out += struct.pack("<I", len(footer))
    for s in footer:
        out += struct.pack("<I", 0) + s.encode() + b"\0"
    return out


def decode(buf: bytes):
    name_end = buf.index(b"\0")
    name = buf[:name_end].decode()
    off = name_end + 1
    (nargs,) = struct.unpack_from("<I", buf, off)
    off += 4
    params = []
    for _ in range(nargs):
        params.append(struct.unpack_from("<5I", buf, off))
        off += 20
    (nstr,) = struct.unpack_from("<I", buf, off)
    off += 4
    strs = []
    for _ in range(nstr):
        off += 4
        e = buf.index(b"\0", off)
        strs.append(buf[off:e].decode())
        off = e + 1
    if off != len(buf):
        raise ValueError(f"trailing bytes: {len(buf) - off}")
    return name, params, strs


def container(ctype: int, code: int, txid: int, payload: bytes = b"") -> bytes:
    return struct.pack("<IHHI", 12 + len(payload), ctype, code, txid) + payload


def ptp_messages(request: str, txid: int, expect_return: bool):
    data = pack(request)
    cmd = container(1, OP_EXEC, txid, struct.pack("<2I", 0, 1 if expect_return else 0))
    dat = container(2, OP_EXEC, txid, data)
    msgs = [("0x9052 command", cmd), ("0x9052 data", dat)]
    if expect_return:
        msgs.append(("0x9053 command", container(1, OP_RET, txid + 1, struct.pack("<3I", 0, 0, 1))))
    return msgs


def selftest() -> int:
    got = pack("FA_GetProperty 0x1000008 0")
    assert len(got) == 15 + 4 + 2 * 20 + 4, len(got)
    assert got[:15] == b"FA_GetProperty\0"
    name, params, strs = decode(got)
    assert name == "FA_GetProperty" and strs == []
    assert params == [(2, 0x1000008, 0, 0, 0), (2, 0, 0, 0, 0)], params
    s = pack("Foo 'abc' 7")
    assert decode(s) == ("Foo", [(4, 0, 0, 0, 4), (2, 7, 0, 0, 0)], ["abc"])
    c = container(1, OP_EXEC, 5, struct.pack("<2I", 0, 1))
    assert c == bytes.fromhex("14000000 0100 5290 05000000 00000000 01000000".replace(" ", "")), c.hex()
    print("selftest ok")
    return 0


def log(text: str):
    LOG.parent.mkdir(parents=True, exist_ok=True)
    with open(LOG, "a") as f:
        f.write(text + "\n")
    print(text)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    ap.add_argument("--selftest", action="store_true")
    sub = ap.add_subparsers(dest="cmd")
    p = sub.add_parser("pack"); p.add_argument("request")
    p = sub.add_parser("ptp"); p.add_argument("request"); p.add_argument("--txid", type=int, default=1)
    p.add_argument("--no-return", action="store_true")
    p = sub.add_parser("decode"); p.add_argument("hex")
    a = ap.parse_args()
    if a.selftest:
        return selftest()
    if a.cmd == "pack":
        log(f"pack {a.request!r}: {pack(a.request).hex()}")
    elif a.cmd == "ptp":
        for label, m in ptp_messages(a.request, a.txid, not a.no_return):
            log(f"{label}: {m.hex()}")
    elif a.cmd == "decode":
        log(f"decode: {decode(bytes.fromhex(a.hex))}")
    else:
        ap.print_help()
    return 0


if __name__ == "__main__":
    sys.exit(main())
