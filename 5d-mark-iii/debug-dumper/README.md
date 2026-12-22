# Diagnostic Portable ROM Dumper

This is a locally compiled diagnostic variant of the Magic Lantern Portable
ROM Dumper. Use the upstream `../autoexec.bin` first. Use this build only if
the upstream dumper freezes, and photograph the last numbered checkpoint shown
on the camera display.

The binary was built from the Magic Lantern `recovery` repository at exact
revision `c01979311c9743f513347ef602e08ac641a06961` with:

```sh
make -j4 \
  CONFIG_CCACHE=n \
  CONFIG_BOOT_FULLFAT=y \
  CONFIG_BOOT_DUMPER=y \
  CONFIG_BOOT_SROM_DUMPER=y
```

- Local checkout (not git): `/mnt/2tb/git/magic-lantern-dumper-debug`.
- Only modified file: `src/reboot.c`; full patched copy in `src/reboot.c` here (GPL, Magic Lantern).
- To rebuild: drop it over `src/reboot.c` of a `recovery` checkout at the revision above.

## Diagnostic checkpoints

- `DBG A` — locate and validate Canon's sector I/O routines
- `DBG B` — initialize the dumper memory allocator
- `DBG C` — initialize the CF card
- `DBG 01` — create the FullFAT manager
- `DBG 02` — register low-level CF block I/O
- `DBG 03` — mount the FAT partition
- `DBG 04` — create/open the output file
- `DBG 05` — allocate a 64 KiB transfer buffer
- `DBG 06` — copy the first ROM block into RAM
- `DBG 07` — write the first block to the CF card

The patch also fixes the transfer-buffer allocation check: the upstream code
tested a stale error variable instead of checking whether `malloc` returned
`NULL`.

## Use after a stock-build freeze

1. Remove the battery, put the card in the reader, and verify that it mounts.
2. Rename `autoexec-debug.bin` to `autoexec.bin` at the card root, replacing
   only the stock dumper binary.
3. Safely eject the card, place it in the camera, and power on with a charged
   battery.
4. If it freezes, photograph the display with the last complete checkpoint.

This is an experimental build compiled with a newer ARM toolchain than the
historical release. Do not use it before trying the preserved upstream binary.

