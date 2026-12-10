# awto-canon

Canon EOS camera research: PTP / EventProc tooling, Magic Lantern ROM dumping, and a 5D Mark III firmware 1.3.3 port.

## Layout

- `5d-mark-iii/` — 5D Mark III (DIGIC 5+), body on fw 1.3.3
  - `README.md` — Magic Lantern Portable ROM Dumper (`autoexec.bin`, GPL, upstream source cited)
  - `canon_probe.py` — read-only PTP probe (allowlist 0x1001/1002/1003/1015, `--force-d1ac`)
  - `canon_evproc.py` — pack/decode EvProc (0x9052) requests and PTP containers; no USB I/O
  - `ptp_device_info.py`, `usb_probe.py`, `ptp_ml_probe.py` — USB/PTP helpers; `USB-DEVELOPMENT.md`
  - `debug-dumper/` — checkpoint build of the ROM dumper, for diagnosing a freeze
  - `diagnostic-port/` — restricted 1.3.3 boot diagnostic (LED heartbeat + PTP opcode 0x9999); source in fork `awto-au/awto-magiclantern`, branch `5d3-133-port`
  - `ghidra/` — 1.3.3 stub migration from 1.1.3/1.2.3: audits, verified stubs, Ghidra scripts
  - `reference/` — Canon firmware provenance (binaries not in repo)

## Rules

- Canon firmware (`.FIR`, updater zips, ROM dumps) is never committed; local copies are in `/vendors/canon/`.
- Camera I/O is read-only unless an issue records the decision; no blind sweeps of 0x9050–0x905f.
- Python deps: `pyusb`.
