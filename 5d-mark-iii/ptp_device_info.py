#!/usr/bin/env python3
"""Query standard, read-only PTP DeviceInfo from the connected 5D Mark III."""

import json
import struct
import sys

import usb.core
import usb.util


CANON_VENDOR_ID = 0x04A9
EOS_5D3_PRODUCT_ID = 0x323A
PTP_CONTAINER_COMMAND = 1
PTP_CONTAINER_DATA = 2
PTP_CONTAINER_RESPONSE = 3
PTP_OC_GET_DEVICE_INFO = 0x1001
PTP_RC_OK = 0x2001


class Reader:
    def __init__(self, data: bytes):
        self.data = data
        self.offset = 0

    def take(self, size: int) -> bytes:
        result = self.data[self.offset : self.offset + size]
        if len(result) != size:
            raise ValueError("truncated PTP DeviceInfo payload")
        self.offset += size
        return result

    def u16(self) -> int:
        return struct.unpack("<H", self.take(2))[0]

    def u32(self) -> int:
        return struct.unpack("<I", self.take(4))[0]

    def string(self) -> str:
        count = self.take(1)[0]
        if count == 0:
            return ""
        raw = self.take(count * 2)
        return raw.decode("utf-16le", errors="replace").rstrip("\x00")

    def u16_array(self) -> list[int]:
        return [self.u16() for _ in range(self.u32())]


def endpoint(interface, direction, transfer_type):
    return usb.util.find_descriptor(
        interface,
        custom_match=lambda item: (
            usb.util.endpoint_direction(item.bEndpointAddress) == direction
            and usb.util.endpoint_type(item.bmAttributes) == transfer_type
        ),
    )


def read_container(ep_in) -> tuple[int, int, int, bytes]:
    first = bytes(ep_in.read(1024 * 1024, timeout=5000))
    if len(first) < 12:
        raise ValueError("short PTP container")
    length, kind, code, transaction = struct.unpack("<IHHI", first[:12])
    data = bytearray(first)
    while len(data) < length:
        data.extend(ep_in.read(length - len(data), timeout=5000))
    return kind, code, transaction, bytes(data[12:length])


def parse_device_info(payload: bytes) -> dict:
    reader = Reader(payload)
    result = {
        "standard_version": reader.u16(),
        "vendor_extension_id": reader.u32(),
        "vendor_extension_version": reader.u16(),
        "vendor_extension_description": reader.string(),
        "functional_mode": reader.u16(),
        "operations_supported": reader.u16_array(),
        "events_supported": reader.u16_array(),
        "device_properties_supported": reader.u16_array(),
        "capture_formats": reader.u16_array(),
        "image_formats": reader.u16_array(),
        "manufacturer": reader.string(),
        "model": reader.string(),
        "device_version": reader.string(),
        "serial_number": reader.string(),
    }
    for key in (
        "operations_supported",
        "events_supported",
        "device_properties_supported",
        "capture_formats",
        "image_formats",
    ):
        result[key] = [f"0x{value:04x}" for value in result[key]]
    return result


def main() -> int:
    device = usb.core.find(idVendor=CANON_VENDOR_ID, idProduct=EOS_5D3_PRODUCT_ID)
    if device is None:
        print(json.dumps({"error": "EOS 5D Mark III not found"}))
        return 2

    configuration = device.get_active_configuration()
    interface = usb.util.find_descriptor(
        configuration,
        custom_match=lambda item: item.bInterfaceClass == 6,
    )
    if interface is None:
        print(json.dumps({"error": "PTP interface not found"}))
        return 3

    ep_in = endpoint(interface, usb.util.ENDPOINT_IN, usb.util.ENDPOINT_TYPE_BULK)
    ep_out = endpoint(interface, usb.util.ENDPOINT_OUT, usb.util.ENDPOINT_TYPE_BULK)
    if ep_in is None or ep_out is None:
        print(json.dumps({"error": "PTP bulk endpoints not found"}))
        return 4

    usb.util.claim_interface(device, interface.bInterfaceNumber)
    try:
        transaction = 0
        command = struct.pack(
            "<IHHI", 12, PTP_CONTAINER_COMMAND, PTP_OC_GET_DEVICE_INFO, transaction
        )
        ep_out.write(command, timeout=5000)
        kind, code, reply_transaction, payload = read_container(ep_in)
        if (kind, code, reply_transaction) != (
            PTP_CONTAINER_DATA,
            PTP_OC_GET_DEVICE_INFO,
            transaction,
        ):
            raise ValueError("unexpected PTP data container")
        response_kind, response_code, response_transaction, _ = read_container(ep_in)
        if (response_kind, response_code, response_transaction) != (
            PTP_CONTAINER_RESPONSE,
            PTP_RC_OK,
            transaction,
        ):
            raise ValueError(f"PTP response failed: 0x{response_code:04x}")
        result = parse_device_info(payload)
        result["usb"] = {
            "bus": device.bus,
            "address": device.address,
            "vendor_id": f"0x{device.idVendor:04x}",
            "product_id": f"0x{device.idProduct:04x}",
        }
        print(json.dumps(result, indent=2, sort_keys=True))
        return 0
    finally:
        usb.util.release_interface(device, interface.bInterfaceNumber)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as error:
        print(json.dumps({"error": str(error)}, indent=2))
        sys.exit(1)
