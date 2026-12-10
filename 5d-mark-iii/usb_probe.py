#!/usr/bin/env python3
"""Read-only JSON probe for Canon still-image/PTP USB interfaces."""

import json
import sys

import usb.core


CANON_VENDOR_ID = 0x04A9
USB_CLASS_STILL_IMAGE = 0x06


def describe(device):
    interfaces = []
    for configuration in device:
        for interface in configuration:
            if interface.bInterfaceClass != USB_CLASS_STILL_IMAGE:
                continue
            interfaces.append(
                {
                    "configuration": configuration.bConfigurationValue,
                    "interface": interface.bInterfaceNumber,
                    "alternate_setting": interface.bAlternateSetting,
                    "class": interface.bInterfaceClass,
                    "subclass": interface.bInterfaceSubClass,
                    "protocol": interface.bInterfaceProtocol,
                    "endpoints": [
                        {
                            "address": endpoint.bEndpointAddress,
                            "attributes": endpoint.bmAttributes,
                            "max_packet_size": endpoint.wMaxPacketSize,
                        }
                        for endpoint in interface
                    ],
                }
            )
    return {
        "vendor_id": device.idVendor,
        "product_id": device.idProduct,
        "bus": device.bus,
        "address": device.address,
        "ptp_interfaces": interfaces,
    }


def main() -> int:
    devices = [
        describe(device)
        for device in usb.core.find(find_all=True, idVendor=CANON_VENDOR_ID)
    ]
    result = {
        "camera_present": any(device["ptp_interfaces"] for device in devices),
        "canon_devices": devices,
    }
    print(json.dumps(result, indent=2, sort_keys=True))
    return 0 if result["camera_present"] else 2


if __name__ == "__main__":
    sys.exit(main())
