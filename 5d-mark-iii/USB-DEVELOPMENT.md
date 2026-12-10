# 5D Mark III USB-assisted development

## Objective

Give an automated development agent a repeatable loop that does not require
removing the CF or SD card for every build:

1. build a deliberately scoped 5D3.133 image;
2. detect the camera and verify the expected ML/PTP protocol version;
3. upload a staged image to the selected card;
4. verify its size and digest before activation;
5. atomically replace `AUTOEXEC.BIN` and reboot;
6. wait for USB re-enumeration and a boot heartbeat;
7. retrieve logs, crash dumps, and a screen snapshot;
8. retain the last known-good image for recovery.

This workflow starts only after the first 5D3.133 build can boot far enough to
register a PTP handler. It does not make the first experimental boot safe.

## Existing building blocks

Magic Lantern already implements a CHDK-compatible PTP extension in
`src/ptp-chdk.c`. The corresponding host client is `tools/ptpcam`. Together
they already support:

- protocol/version probing;
- arbitrary memory reads and writes;
- function calls;
- file upload and download;
- soft reboot and firmware-update reboot;
- a GDB command proxy.

The 5D3 uses `A:/` for CF and `B:/` for SD. A development command must require
the target explicitly; it must never guess when both cards are mounted.

The 1.3.3 ROM entry required to register these USB extensions has been
recovered as `ptp_register_handler = 0xFF3FDFB4`.

## Screen capture

There are three useful levels:

1. **Stock Canon remote-view image** — available before ML boots, but normally
   represents the live-view feed rather than the complete rear-LCD/ML overlay.
2. **ML screenshot to card, then PTP download** — simplest reliable first
   implementation. Invoke `take_screenshot`, save to a unique path under
   `ML/LOGS`, download it, then remove it.
3. **Direct PTP screenshot response** — preferred later implementation. Render
   BMP/YUV into a bounded RAM buffer and return it directly over PTP, avoiding
   card writes and making repeated visual checks faster.

The first development milestone should use option 2. Option 3 should be added
only after the display and VRAM constants are verified for firmware 1.3.3.

## Safe deployment protocol

Uploading directly over the active `AUTOEXEC.BIN` is avoidable. The host should
upload `A:/AUTOEXEC.NEW` or `B:/AUTOEXEC.NEW`, while the camera-side handler:

- checks a small manifest containing model `5D3`, firmware `1.3.3`, size, and
  SHA-256;
- rejects a build for another model or firmware;
- renames the current image to `AUTOEXEC.GOOD`;
- renames the verified staged image to `AUTOEXEC.BIN`;
- writes a pending-boot marker and reboots.

After successful initialization, ML clears the marker and sends a heartbeat.
If the marker remains after a watchdog-assisted or manual recovery boot, the
host offers restoration of `AUTOEXEC.GOOD`. The agent must not automatically
retry a build that failed to produce a heartbeat.

## Agent command surface

A single host wrapper should expose machine-readable commands:

```text
ml5d3 status
ml5d3 deploy --card cf build/autoexec.bin
ml5d3 deploy --card sd build/autoexec.bin
ml5d3 reboot
ml5d3 screenshot out/boot.bmp
ml5d3 logs pull out/run-id/
ml5d3 memory read ADDRESS LENGTH output.bin
ml5d3 recover --card cf
```

Each command should emit JSON containing camera model/firmware, USB identity,
operation status, elapsed time, and any remote paths. Destructive or executable
memory operations remain disabled by default and require a separate explicit
developer mode.

`usb_probe.py` is the first read-only host component. It reports Canon devices,
PTP interfaces, and endpoints as JSON without claiming an interface or sending
commands. It is suitable for connection monitoring while the transport client
is developed.

`ptp_device_info.py` performs the first standard PTP transaction. It sends only
`GetDeviceInfo` (`0x1001`) and reports the camera identity, firmware string,
and advertised operations as JSON. It does not open a PTP session or alter
camera state.

`ptp_ml_probe.py` opens a temporary PTP session, requests only the
Magic Lantern/CHDK protocol version (`0x9999`, subcommand zero), and closes the
session. An unsupported-operation response distinguishes a stock-only boot
from a running ML USB transport.

The legacy `tools/ptpcam` client currently requires a 32-bit host ABI and the
libusb-0.1 development headers. The development host has PyUSB/libusb-1.0, so a
small native Python transport is preferable to weakening the legacy client's
explicit pointer-width safety check.

## Hardware limitation

USB cannot remove and reinsert the battery or operate the power switch. A hard
lock before the USB stack is alive still requires manual recovery unless a
separate, electrically isolated power-control fixture is added. The normal
development loop must therefore use bounded boot stages, visible LED progress
codes, persistent early-boot logs, and a known-good card image.
