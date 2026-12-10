// Seed verified labels for a Canon EOS 5D Mark III 1.3.3 ROM1 dump.
// @category Canon

import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.mem.MemoryBlock;
import ghidra.program.model.symbol.SourceType;

public class Seed5D3_133 extends GhidraScript {
    private void label(Address address, String name) throws Exception {
        currentProgram.getSymbolTable().createLabel(
            address, name, SourceType.USER_DEFINED
        );
        println(name + " = " + address);
    }

    @Override
    public void run() throws Exception {
        if (!"ROM1.BIN".equals(currentProgram.getName())) {
            throw new IllegalStateException(
                "Seed5D3_133 must run against ROM1.BIN, not " +
                currentProgram.getName()
            );
        }

        Address entry = toAddr(0xFF0C0000L);
        Address reset = toAddr(0xFF0C000CL);

        disassemble(entry);
        disassemble(reset);

        Function entryFunction = getFunctionAt(entry);
        if (entryFunction == null) {
            entryFunction = createFunction(entry, "firmware_entry_133");
        }
        else {
            entryFunction.setName("firmware_entry_133", SourceType.USER_DEFINED);
        }

        Function resetFunction = getFunctionContaining(reset);
        if (resetFunction == null) {
            createFunction(reset, "firmware_reset_133");
        }

        currentProgram.getSymbolTable().addExternalEntryPoint(entry);

        label(reset, "firmware_reset_133");
        label(toAddr(0xFF0C0004L), "gaonisoy_signature");
        label(toAddr(0xFF9ADCE4L), "dryos_2_3_release_0044_string");
        label(toAddr(0xFFA138C8L), "dryos_2_3_release_0049_string");
        label(toAddr(0xFFE60038L), "camera_model_string");
        label(toAddr(0xFFF40058L), "canon_internal_version_string");

        MemoryBlock rom = currentProgram.getMemory().getBlock(entry);
        if (rom != null) {
            rom.setWrite(false);
            rom.setExecute(true);
        }

        println("Verified 5D3.133 seed labels applied.");
    }
}

