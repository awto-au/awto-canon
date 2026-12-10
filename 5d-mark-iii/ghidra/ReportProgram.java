// Print compact statistics for the current Ghidra program.
// @category Canon

import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Data;
import ghidra.program.model.listing.DataIterator;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;
import ghidra.program.model.mem.MemoryBlock;

public class ReportProgram extends GhidraScript {
    @Override
    public void run() throws Exception {
        long instructions = 0;
        long definedData = 0;

        InstructionIterator instructionIterator =
            currentProgram.getListing().getInstructions(true);
        while (instructionIterator.hasNext()) {
            instructionIterator.next();
            instructions++;
        }

        DataIterator dataIterator = currentProgram.getListing().getDefinedData(true);
        while (dataIterator.hasNext()) {
            dataIterator.next();
            definedData++;
        }

        println("PROGRAM=" + currentProgram.getName());
        println("LANGUAGE=" + currentProgram.getLanguageID());
        println("COMPILER=" + currentProgram.getCompilerSpec().getCompilerSpecID());
        println("FUNCTIONS=" + currentProgram.getFunctionManager().getFunctionCount());
        println("INSTRUCTIONS=" + instructions);
        println("DEFINED_DATA=" + definedData);

        for (MemoryBlock block : currentProgram.getMemory().getBlocks()) {
            println(
                "BLOCK=" + block.getName() + " " + block.getStart() + "-" +
                block.getEnd() + " size=" + block.getSize() +
                " r=" + block.isRead() + " w=" + block.isWrite() +
                " x=" + block.isExecute()
            );
        }

        Function entry = getFunctionAt(toAddr(0xFF0C0000L));
        Function reset = getFunctionContaining(toAddr(0xFF0C000CL));
        println("ENTRY_FUNCTION=" + (entry == null ? "missing" : entry.getName()));
        println("RESET_FUNCTION=" + (reset == null ? "missing" : reset.getName()));
    }
}

