# Canon EOS 5D Mark III 1.3.3 Ghidra notes

The private Ghidra project is stored outside this repository at:

`/home/dan/ghidra-projects/Canon-5D3-133.gpr`

The Canon ROM images are proprietary and remain only in the private dump
directory. They are not copied into this repository.

## Mapping

- `ROM0.BIN`: asset ROM, loaded as a separate program at `0xF0000000`
- `ROM1.BIN`: code ROM, loaded at its useful mirror base `0xFF000000`
- ROM1 file offset `0x000C0000` therefore maps to firmware entry
  `0xFF0C0000`
- Processor language: `ARM:LE:32:v5t:default`

`Seed5D3_133.java` adds only labels verified directly against this 1.3.3 dump.
Addresses from the existing 5D3.113 and 5D3.123 `stubs.S` files must be treated
as candidates until their code or string context is matched in 1.3.3.

`ReportProgram.java` prints compact program statistics after a headless pass.
`MarkAssetRom.java` marks the ROM0 memory block read-only and non-executable.
`AuditStubCandidates.java` compares old Magic Lantern ROM stub addresses with
the current Ghidra function boundaries without applying unverified labels.
`ListFunctionsInRange.java` exports inferred function starts from selected ROM
ranges for manual and scripted matching.

`stubs-133-verified.csv` is the conservative symbol ledger. Every entry has
direct evidence in the 1.3.3 image; absence from that file means a symbol is
still unverified. `ApplyVerifiedStubs133.java` applies the verified ROM-function
names to the private Ghidra project.

`generate_stubs_133.py` produces `stubs-133-draft.S` from the 1.2.3 stub file,
the verified ledger, and the migration status. It preserves corroborated RAM
targets but comments out every unresolved declaration. The result is an
analysis draft, deliberately not a camera-loadable platform.

The initial migration found that the three adjacent GUI callable entries moved
by eight bytes from firmware 1.2.3. The old addresses point into epilogues or
literal data in 1.3.3 and must not be reused.

`stub-migration-123-to-133.csv` is the raw audit of all 130 numeric declarations
from the 1.2.3 stub file. `stub-migration-status.csv` merges that audit with the
verified ledger and separates the minimal-boot symbols from later port work.
The audit also retains RAM and MMIO declarations: a referenced unchanged RAM
target is useful corroboration, but is not automatically promoted to verified.

The 1.3.3 allocator wrappers are `_malloc` at `0xFF0C8180` and `_free` at
`0xFF0C81D8`; both moved eight bytes from 1.2.3. The vector literal table
confirms the DryOS `task_dispatch_hook` remains at RAM address `0x00023D00`.
The same vector table verifies `pre_isr_hook = 0x00023D08` and
`post_isr_hook = 0x00023D0C`. The copied scheduler literal table verifies
`task_max = 0x00025024`.
The reset-vector and SRM tables also confirm `current_interrupt = 0x00000674`.
Early startup copies the DryOS image from ROM `0xFF9F27CC` to RAM `0x1900`.
This maps ROM `0xFF9FECF4` to RAM `0xDE28`; the mapped routine loads the active
task through literal `0x23E14`, calls its entry point, and then performs task
exit bookkeeping. This verifies both `task_trampoline = 0x0000DE28` and
`current_task = 0x00023E14` unchanged from 1.2.3. Address `0x23E18` is a
different adjacent scheduler global and must not be substituted.
The same ROM-to-RAM mapping verifies the five-argument HPTimer routine at RAM
`0x00007308` (ROM source `0xFF9F81D4`) and the three-argument task-info routine
at RAM `0x00019918` (ROM source `0xFFA0A7E4`).

Across the core audio, property, ExMem, SRM, eventproc, and RTC APIs, an
eight-byte insertion leaves the old 1.2.3 entries in a preceding epilogue or
string while the argument-compatible 1.3.3 entry begins at `old + 8`.
`PowerAudioOutput` is the notable exception: it is intentionally a tiny
no-argument tail wrapper and remains at `0xFF1379D0`.

The ENGIO API moved more substantially. Direct signature recovery identifies
the two-argument `_EngDrvOut` wrapper at `0xFF290DA0`, one-argument
`shamem_read` at `0xFF290E80`, and the sentinel-terminated address/value list
writer `_engio_write` at `0xFF2910FC`.

The three-argument PTP operation registrar is `ptp_register_handler` at
`0xFF3FDFB4`. It takes opcode, callback, and private data in `r0-r2`, searches
the PTP operation list, and allocates or replaces a 16-byte handler record.
This is the key entry needed for USB-assisted development.

The file-I/O block remains in the broader `0xFF30xxxx` region, but the 1.2.3
stub addresses do not identify 1.3.3 function entries and must not be copied
unchanged. The verified 1.3.3 FIO cluster is `0xFF30E518` through
`0xFF30F970`. It was recovered from direct Canon diagnostic call sites,
FileIO dispatch-table offsets, function signatures, diagnostic strings, and
paired directory-enumeration call sequences. In particular, `0xFF30F00C` is
the two-path rename wrapper; create-directory is the single-path wrapper at
`0xFF30F1D4`.

