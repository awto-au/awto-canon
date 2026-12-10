// Export functions whose entry points fall inside an address range.
// @category Canon

import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.FunctionIterator;
import ghidra.program.model.listing.Instruction;

import java.io.File;
import java.io.PrintWriter;

public class ListFunctionsInRange extends GhidraScript {
    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        if (args.length != 3) {
            throw new IllegalArgumentException(
                "Usage: ListFunctionsInRange.java <start> <end> <report.csv>"
            );
        }

        Address start = toAddr(Long.decode(args[0]));
        Address end = toAddr(Long.decode(args[1]));
        File report = new File(args[2]);

        try (PrintWriter writer = new PrintWriter(report)) {
            writer.println("entry,size,name,first_instruction");
            FunctionIterator functions =
                currentProgram.getFunctionManager().getFunctions(start, true);
            int count = 0;
            while (functions.hasNext()) {
                Function function = functions.next();
                if (function.getEntryPoint().compareTo(end) >= 0) {
                    break;
                }
                Instruction instruction = getInstructionAt(function.getEntryPoint());
                writer.printf(
                    "%s,%d,%s,%s%n",
                    function.getEntryPoint(), function.getBody().getNumAddresses(),
                    function.getName(),
                    instruction == null ? "" : instruction.toString().replace(',', ';')
                );
                count++;
            }
            println("Exported " + count + " functions into " + report);
        }
    }
}

