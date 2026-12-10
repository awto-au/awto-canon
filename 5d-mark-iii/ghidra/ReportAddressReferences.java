// Report code references to one or more ROM addresses.
// @category Canon

import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.Reference;
import ghidra.program.model.symbol.ReferenceIterator;

public class ReportAddressReferences extends GhidraScript {
    @Override
    public void run() throws Exception {
        for (String argument : getScriptArgs()) {
            Address target = toAddr(Long.decode(argument));
            println("TARGET " + target);
            ReferenceIterator references =
                currentProgram.getReferenceManager().getReferencesTo(target);
            int count = 0;
            while (references.hasNext()) {
                Reference reference = references.next();
                Address from = reference.getFromAddress();
                Function function = getFunctionContaining(from);
                println(
                    "  " + from + " " + reference.getReferenceType() + " " +
                    (function == null ? "<no function>" :
                        function.getName() + "@" + function.getEntryPoint())
                );
                count++;
            }
            println("  count=" + count);
        }
    }
}
