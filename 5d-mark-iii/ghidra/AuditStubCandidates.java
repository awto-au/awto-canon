// Audit Magic Lantern NSTUB ROM addresses against the current Ghidra program.
// @category Canon

import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.mem.Memory;
import ghidra.program.model.symbol.Reference;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileReader;
import java.io.PrintWriter;
import java.util.Iterator;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class AuditStubCandidates extends GhidraScript {
    private static final Pattern NSTUB = Pattern.compile(
        "NSTUB\\(\\s*(0x[0-9a-fA-F]+)\\s*,\\s*([A-Za-z0-9_]+)"
    );

    private String bytesAt(Memory memory, Address address, int count) {
        byte[] bytes = new byte[count];
        try {
            memory.getBytes(address, bytes);
        }
        catch (Exception error) {
            return "";
        }

        StringBuilder result = new StringBuilder();
        for (byte value : bytes) {
            result.append(String.format("%02x", value & 0xff));
        }
        return result.toString();
    }

    private int referenceCount(Address address) {
        int count = 0;
        Iterator<Reference> references = currentProgram.getReferenceManager()
            .getReferencesTo(address);
        while (references.hasNext()) {
            references.next();
            count++;
        }
        return count;
    }

    @Override
    public void run() throws Exception {
        String[] args = getScriptArgs();
        if (args.length != 2) {
            throw new IllegalArgumentException(
                "Usage: AuditStubCandidates.java <stubs.S> <report.csv>"
            );
        }

        File source = new File(args[0]);
        File report = new File(args[1]);

        try (
            BufferedReader reader = new BufferedReader(new FileReader(source));
            PrintWriter writer = new PrintWriter(report)
        ) {
            writer.println(
                "name,old_address,address_space,reference_count,status," +
                "current_function,function_entry,instruction,first_8_bytes"
            );

            String line;
            int checked = 0;
            while ((line = reader.readLine()) != null) {
                String trimmed = line.trim();
                if (trimmed.startsWith("//")) {
                    continue;
                }

                Matcher matcher = NSTUB.matcher(line);
                if (!matcher.find()) {
                    continue;
                }

                long value = Long.parseUnsignedLong(matcher.group(1).substring(2), 16);
                String name = matcher.group(2);

                Address address = toAddr(value);
                String addressSpace = Long.compareUnsigned(value, 0xff000000L) >= 0 ?
                    "rom" : Long.compareUnsigned(value, 0xc0000000L) >= 0 ?
                    "mmio" : "ram";
                int references = referenceCount(address);
                if (!currentProgram.getMemory().contains(address)) {
                    writer.printf(
                        "%s,%s,%s,%d,outside,,,,%n",
                        name, address, addressSpace, references
                    );
                    checked++;
                    continue;
                }

                Function exact = getFunctionAt(address);
                Function containing = getFunctionContaining(address);
                Instruction instruction = getInstructionAt(address);
                String status = exact != null ? "exact_function" :
                    containing != null ? "inside_function" :
                    instruction != null ? "instruction" : "undefined";
                String functionName = containing == null ? "" : containing.getName();
                String functionEntry = containing == null ? "" :
                    containing.getEntryPoint().toString();
                String mnemonic = instruction == null ? "" : instruction.getMnemonicString();

                writer.printf(
                    "%s,%s,%s,%d,%s,%s,%s,%s,%s%n",
                    name, address, addressSpace, references, status, functionName,
                    functionEntry, mnemonic, bytesAt(currentProgram.getMemory(), address, 8)
                );
                checked++;
            }

            println("Audited " + checked + " numeric stub candidates into " + report);
        }
    }
}

