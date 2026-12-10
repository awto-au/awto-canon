# Canon 5D Mark III 1.3.3 diagnostic port

This is the first restricted boot diagnostic for the Magic Lantern 5D3 1.3.3
port. It is not a normal Magic Lantern release and it has not been copied to a
camera card.

## Built artifact

- Source: `awto-au/awto-magiclantern` branch `5d3-133-port` (commit `0baca37cc`); local clone `/mnt/2tb/git/magiclantern_simplified`
- Platform: `platform/5D3.133`
- Binary: `platform/5D3.133/build/autoexec.bin`
- Size: 1,696 bytes
- SHA-256: `d7eeb0414d24aadf0edaa6e1840fe16518572531b0c3188ffed4966c33e91597`
- Inner payload: 1,024 bytes
- Inner SHA-256: `13ba8eacf44f056ea234f8f3d1bcdd7734cab7f7a2d978a28a2167860cd2e016`
- Source revision at build: `142472e95 dev`

Rebuild with:

```sh
make -C /mnt/2tb/git/magiclantern_simplified/platform/5D3.133 \
  build/autoexec.bin
```

## Deliberate scope

The binary preserves Canon startup, starts one small diagnostic task, blinks
the known card LED, and registers one read-only USB/PTP request. It does not
include ML menus, display overlays, property writes, shooting hooks, audio,
modules, file transfer, memory access, or function-call commands.

USB opcode `0x9999` accepts only subcommand zero and returns diagnostic
protocol version `0.1`. Every other subcommand returns
`ParameterNotSupported` (`0x2006`). The host probe is
`../ptp_ml_probe.py`.

The wrapper checks the 1.3.3 firmware signature before changing the boot path.
The value recomputed from the private ROM dump is `0x3A260017`. A mismatch
uses only the known card LED; the unverified direct-display error path is not
linked into this build.

## LED sequence

After Canon's init task returns, the diagnostic waits five seconds before
registering its USB handler.

- Registration success: two 250 ms pulses, then a longer pause.
- Registration failure: three 100 ms pulses, then a longer pause.
- Task heartbeat: one 100 ms pulse every three seconds.

The LED heartbeat shows that the diagnostic task is alive; USB probing is
still required to prove that the handler registration succeeded.

## Static verification completed

- Build and link completed with no undefined symbols.
- The generated inner image links only entry/version/stubs, `boot-d45`, the
  two diagnostic objects, cache synchronization, and unused archive inputs.
- The autoexec wrapper excludes direct-display and font objects.
- Boot relocation points and Canon BSS end were checked directly against the
  1.3.3 ROM dump.
- The linked absolute symbols are limited to the evidence-backed boot, task,
  sleep, and PTP registration addresses.

## Test status

Not yet installed or executed on the camera. Treat the first boot as a porting
experiment: use a fully charged battery and a dedicated bootable card, and be
prepared to remove the battery if startup locks before USB becomes available.
