// Mark a raw asset ROM as readable data rather than executable memory.
// @category Canon

import ghidra.app.script.GhidraScript;
import ghidra.program.model.mem.MemoryBlock;

public class MarkAssetRom extends GhidraScript {
    @Override
    public void run() throws Exception {
        for (MemoryBlock block : currentProgram.getMemory().getBlocks()) {
            block.setRead(true);
            block.setWrite(false);
            block.setExecute(false);
            println("Marked asset block read-only/non-executable: " + block.getName());
        }
    }
}

