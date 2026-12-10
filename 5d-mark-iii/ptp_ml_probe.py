#!/usr/bin/env python3
"""Probe the read-only Magic Lantern/CHDK PTP version command."""

import json
import struct
import sys

import usb.core
import usb.util


VID = 0x04A9
PID = 0x323A
COMMAND = 1
RESPONSE = 3
OPEN_SESSION = 0x1002
CLOSE_SESSION = 0x1003
CHDK = 0x9999
CHDK_VERSION = 0
OK = 0x2001


def find_endpoint(interface, direction):
    return usb.util.find_descriptor(
        interface,
        custom_match=lambda item: (
            usb.util.endpoint_direction(item.bEndpointAddress) == direction
            and usb.util.endpoint_type(item.bmAttributes)
            == usb.util.ENDPOINT_TYPE_BULK
        ),
    )


def command(code, transaction, *params):
    return struct.pack(
        "<IHHI" + "I" * len(params),
        12 + 4 * len(params),
        COMMAND,
        code,
        transaction,
        *params,
    )


def response(ep_in):
    raw = bytes(ep_in.read(4096, timeout=5000))
    if len(raw) < 12:
        raise ValueError("short PTP response")
    length, kind, code, transaction = struct.unpack("<IHHI", raw[:12])
    while len(raw) < length:
        raw += bytes(ep_in.read(length - len(raw), timeout=5000))
    params = list(struct.unpack("<" + "I" * ((length - 12) // 4), raw[12:length]))
    return kind, code, transaction, params


def main():
    device = usb.core.find(idVendor=VID, idProduct=PID)
    if device is None:
        print(json.dumps({"camera_present": False}))
        return 2
    interface = usb.util.find_descriptor(
        device.get_active_configuration(),
        custom_match=lambda item: item.bInterfaceClass == 6,
    )
    ep_in = find_endpoint(interface, usb.util.ENDPOINT_IN)
    ep_out = find_endpoint(interface, usb.util.ENDPOINT_OUT)
    usb.util.claim_interface(device, interface.bInterfaceNumber)
    opened = False
    try:
        ep_out.write(command(OPEN_SESSION, 0, 1), timeout=5000)
        kind, code, transaction, _ = response(ep_in)
        if (kind, code, transaction) != (RESPONSE, OK, 0):
            raise ValueError(f"OpenSession failed: 0x{code:04x}")
        opened = True

        ep_out.write(command(CHDK, 1, CHDK_VERSION), timeout=5000)
        kind, code, transaction, params = response(ep_in)
        result = {
            "camera_present": True,
            "ml_ptp_available": kind == RESPONSE and code == OK,
            "response_code": f"0x{code:04x}",
        }
        if result["ml_ptp_available"] and len(params) >= 2:
            result["ml_ptp_version"] = {"major": params[0], "minor": params[1]}
        print(json.dumps(result, indent=2, sort_keys=True))
        return 0 if result["ml_ptp_available"] else 3
    finally:
        if opened:
            try:
                ep_out.write(command(CLOSE_SESSION, 2), timeout=5000)
                response(ep_in)
            except Exception:
                pass
        usb.util.release_interface(device, interface.bInterfaceNumber)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as error:
        print(json.dumps({"error": str(error)}, indent=2))
        sys.exit(1)
