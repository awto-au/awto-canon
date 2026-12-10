# Canon EOS 5D Mark III firmware dumper

This directory contains a preserved copy of a1ex's Magic Lantern **Portable
ROM Dumper**. It is a standalone diagnostic program, not a Magic Lantern build
and not a Canon firmware update.

The upstream Magic Lantern thread lists the EOS 5D Mark III as tested in QEMU
and reports both `ROM0.BIN` and `ROM1.BIN` as valid. The dumper is generic, so
the same `autoexec.bin` is used for both of the commonly supported 5D Mark III
Canon firmware versions (`1.1.3` and `1.2.3`).

## Files

- `autoexec.bin` — Portable ROM Dumper, upstream release dated 2020-08-17.
- `SHA256SUMS` — checksum for the preserved binary.
- `debug-dumper/` — locally compiled checkpoint build for diagnosing a freeze;
  try the preserved upstream binary first.
- `diagnostic-port/` — build record and test protocol for the deliberately
  restricted 5D3 firmware 1.3.3 port heartbeat.

Binary provenance:

- Upstream: <https://a1ex.magiclantern.fm/debug/portable-rom-dumper/autoexec.bin>
- Official thread: <https://www.magiclantern.fm/forum/index.php?topic=16534.0>
- Preserved download: <https://web.archive.org/web/20250903073738id_/https://a1ex.magiclantern.fm/debug/portable-rom-dumper/autoexec.bin>
- Upstream source branch/commit: Magic Lantern `recovery`, `c019793`, built
  from `platform/portable.000` with `CONFIG_BOOT_FULLFAT=y`,
  `CONFIG_BOOT_DUMPER=y`, and `CONFIG_BOOT_SROM_DUMPER=y`.

## Requirements

- The camera's boot flag must already be enabled (for example, Magic Lantern
  was previously installed).
- The memory card must already be marked bootable.
- Use a dedicated, empty FAT12/FAT16/FAT32 card. **exFAT does not work.**
- Use a fully charged battery. Do not interrupt the camera while it is dumping.

The standalone binary is the appropriate upstream dumper for an already
Magic-Lantern-enabled 5D Mark III. There is no model-specific 5D3 dumper FIR in
the Portable ROM Dumper download list.

## Use

1. Back up and remove any files you care about from the card.
2. Verify the binary before copying it:

   ```sh
   sha256sum -c SHA256SUMS
   ```

3. Copy `autoexec.bin` to the root of the bootable FAT card.
4. With the camera off, insert the card and then power on the camera.
5. Wait for the on-camera dumper to finish before powering off or removing the
   card.
6. Copy the resulting `ROM0.BIN`, `ROM1.BIN`, `ROM0.MD5`, and `ROM1.MD5` files
   to a computer.
7. Check the dump checksums:

   ```sh
   md5sum -c ROM0.MD5
   md5sum -c ROM1.MD5
   ```

Keep the ROM files private; they contain copyrighted Canon firmware and are
not included here. If either checksum fails, discard the failed dump and repeat
the process on a freshly formatted dedicated card.

## Safety notes

This tool reads the camera ROM and writes copies to the card; it is not
intended to modify camera firmware. Running unofficial camera code still has
risk. Use only on a Canon EOS 5D Mark III with an existing boot flag, and keep
the battery charged throughout the operation.
