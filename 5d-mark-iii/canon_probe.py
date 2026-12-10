#!/usr/bin/env python3
"""Read-only PTP probe for a Canon EOS body (USB 04a9). Queries only; never writes.

Usage: python3 5d-mark-iii/canon_probe.py [--vid 04a9] [--pid 323a]
Opcodes (allowlist, nothing else is ever sent):
  0x1001 GetDeviceInfo   0x1002 OpenSession   0x1003 CloseSession
  0x1015 GetDevicePropValue (only 0xD1AC shutter count, DIGIC <= 5)
Log: ./tmp/logs/canon_probe.log (every container, hex and decoded).
Timeouts: each bulk transfer 5000 ms. Expected reply on this body is < 1 s;
5 s = 5x the expected worst case, fails loudly with the op name.
"""
import argparse
import struct
import sys
from pathlib import Path

import usb.core
import usb.util

from _repo import LOGS

LOG = LOGS / "canon_probe.log"
ALLOWED = {0x1001, 0x1002, 0x1003, 0x1015}
TIMEOUT_MS = 5000
CMD, DATA, RESP = 1, 2, 3
RC = {0x2001: "OK", 0x2002: "GeneralError", 0x2005: "OperationNotSupported",
      0x2019: "DeviceBusy", 0x201D: "InvalidParameter", 0x2003: "SessionNotOpen"}


def log(line: str):
    LOG.parent.mkdir(parents=True, exist_ok=True)
    with open(LOG, "a") as f:
        f.write(line + "\n")
    print(line)


def container(ctype, code, txid, payload=b""):
    return struct.pack("<IHHI", 12 + len(payload), ctype, code, txid) + payload


class Ptp:
    def __init__(self, dev):
        self.dev = dev
        self.txid = 0
        cfg = dev.get_active_configuration()
        intf = cfg[(0, 0)]
        self.intf = intf
        self.ep_out = usb.util.find_descriptor(intf, custom_match=lambda e:
            usb.util.endpoint_direction(e.bEndpointAddress) == usb.util.ENDPOINT_OUT and
            usb.util.endpoint_type(e.bmAttributes) == usb.util.ENDPOINT_TYPE_BULK)
        self.ep_in = usb.util.find_descriptor(intf, custom_match=lambda e:
            usb.util.endpoint_direction(e.bEndpointAddress) == usb.util.ENDPOINT_IN and
            usb.util.endpoint_type(e.bmAttributes) == usb.util.ENDPOINT_TYPE_BULK)
        if not self.ep_out or not self.ep_in:
            raise RuntimeError("bulk endpoints not found on interface 0")

    def _read_all(self, op):
        buf = b""
        while True:
            try:
                chunk = bytes(self.ep_in.read(0x4000, timeout=TIMEOUT_MS))
            except usb.core.USBError as e:
                raise RuntimeError(f"{op}: no reply within {TIMEOUT_MS} ms ({e})")
            buf += chunk
            if len(buf) >= 4 and len(buf) >= struct.unpack_from("<I", buf)[0]:
                break
        return buf

    def transact(self, code, params=()):
        if code not in ALLOWED:
            raise ValueError(f"opcode {code:#06x} is not on the read-only allowlist")
        self.txid += 1
        t = self.txid
        cmd = container(CMD, code, t, b"".join(struct.pack("<I", p) for p in params))
        log(f"-> op {code:#06x} params={list(params)} txid={t} {cmd.hex()}")
        self.ep_out.write(cmd, timeout=TIMEOUT_MS)
        data = b""
        while True:
            raw = self._read_all(f"{code:#06x}")
            ctype = struct.unpack_from("<H", raw, 4)[0]
            if ctype == DATA:
                data += raw[12:]
                continue
            if ctype == RESP:
                rc = struct.unpack_from("<H", raw, 6)[0]
                log(f"<- resp {RC.get(rc, hex(rc))} ({rc:#06x}) data={len(data)} bytes")
                return rc, data
            raise RuntimeError(f"unexpected container type {ctype}")


def decode_str(b, off):
    n = b[off]
    if n == 0:
        return "", off + 1
    s = b[off + 1:off + 1 + 2 * (n - 1)].decode("utf-16le", "replace")
    return s, off + 1 + 2 * n


def decode_device_info(b):
    """PTP DeviceInfo: StandardVersion u16, VendorExtID u32, VendorExtVer u16, VendorExtDesc str,
    FunctionalMode u16, then arrays (u32 count + u16 items): ops, events, props, capture fmts,
    image fmts; then Manufacturer, Model, DeviceVersion, SerialNumber (PTP strings)."""
    std_ver, vendor_ext_id, _ext_ver = struct.unpack_from("<HIH", b, 0)
    off = 8
    ext_desc, off = decode_str(b, off)
    off += 2  # FunctionalMode

    def arr16():
        nonlocal off
        n = struct.unpack_from("<I", b, off)[0]; off += 4
        vals = list(struct.unpack_from(f"<{n}H", b, off)); off += 2 * n
        return vals

    ops = arr16(); events = arr16(); props = arr16(); arr16(); arr16()
    manufacturer, off = decode_str(b, off)
    model, off = decode_str(b, off)
    dev_ver, off = decode_str(b, off)
    serial, off = decode_str(b, off)
    return {"manufacturer": manufacturer, "model": model, "device_version": dev_ver,
            "serial": serial, "ops": ops, "events": events, "props": props,
            "vendor_ext_id": vendor_ext_id, "vendor_ext": ext_desc, "std_version": std_ver}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    ap.add_argument("--vid", default="04a9")
    ap.add_argument("--pid", default="323a")
    ap.add_argument("--force-d1ac", action="store_true",
                    help="read 0xD1AC even if the body does not advertise it (read-only)")
    a = ap.parse_args()
    vid, pid = int(a.vid, 16), int(a.pid, 16)
    dev = usb.core.find(idVendor=vid, idProduct=pid)
    if dev is None:
        log(f"no device {vid:04x}:{pid:04x}; connect the camera (EOS Utility closed) and retry")
        return 1
    log(f"== canon_probe {vid:04x}:{pid:04x} read-only; allowlist {sorted(hex(x) for x in ALLOWED)}")
    try:
        if dev.is_kernel_driver_active(0):
            dev.detach_kernel_driver(0)
    except (NotImplementedError, usb.core.USBError):
        pass
    try:
        usb.util.claim_interface(dev, 0)
    except usb.core.USBError as e:
        log(f"cannot claim interface 0 ({e}); close gvfs / EOS Utility / Image Capture and retry")
        return 2
    rc = 1
    try:
        p = Ptp(dev)
        rc_i, data = p.transact(0x1001)
        if rc_i != 0x2001:
            log("GetDeviceInfo failed; stopping")
            return 3
        info = decode_device_info(data)
        log(f"device: {info['manufacturer']} / {info['model']} / fw {info['device_version']} / serial {info['serial']}")
        log(f"vendor extension: id {info['vendor_ext_id']:#x} '{info['vendor_ext']}' std v{info['std_version'] / 100:.2f}")
        log(f"ops advertised ({len(info['ops'])}): " + " ".join(f"{x:#06x}" for x in info["ops"]))
        log(f"props advertised ({len(info['props'])}): " + " ".join(f"{x:#06x}" for x in info["props"]))
        rc_o, _ = p.transact(0x1002, (1,))
        if rc_o not in (0x2001, 0x201E):
            log("OpenSession failed; stopping")
            return 4
        if 0xD1AC in info["props"] or a.force_d1ac:
            if 0xD1AC not in info["props"]:
                log("0xD1AC not advertised; reading anyway (--force-d1ac)")
            rc_s, v = p.transact(0x1015, (0xD1AC,))
            if rc_s == 0x2001 and len(v) >= 4:
                log(f"shutter count (0xD1AC): {struct.unpack_from('<I', v)[0]}")
            else:
                log(f"0xD1AC read returned {rc_s:#06x}")
        else:
            log("0xD1AC not advertised by this body; no shutter-count read (use --force-d1ac)")
        p.transact(0x1003)
        rc = 0
    except Exception as e:  # noqa: BLE001 - log any failure, then stop
        log(f"ERROR: {e}")
        rc = 5
    finally:
        try:
            usb.util.release_interface(dev, 0)
        except Exception:  # noqa: BLE001
            pass
    return rc


if __name__ == "__main__":
    sys.exit(main())
