// Apply only symbols verified directly against the Canon 5D Mark III 1.3.3 ROM.
// @category Canon

import ghidra.app.script.GhidraScript;
import ghidra.program.model.address.Address;
import ghidra.program.model.listing.Function;
import ghidra.program.model.symbol.SourceType;

public class ApplyVerifiedStubs133 extends GhidraScript {
    private void nameFunction(long value, String name) throws Exception {
        Address address = toAddr(value);
        Function function = getFunctionAt(address);
        if (function == null) {
            Function containing = getFunctionContaining(address);
            if (containing != null) {
                createLabel(address, name, true, SourceType.USER_DEFINED);
                println(name + " = " + address + " (callable entry inside " +
                    containing.getName() + ")");
                return;
            }
            function = createFunction(address, name);
        } else {
            function.setName(name, SourceType.USER_DEFINED);
        }
        if (function == null) {
            throw new IllegalStateException("Could not create function " + name + " at " + address);
        }
        println(name + " = " + address);
    }

    @Override
    public void run() throws Exception {
        nameFunction(0xff0c1ca0L, "cstart");
        nameFunction(0xff0c52a0L, "init_task");
        nameFunction(0xff0c8180L, "_malloc");
        nameFunction(0xff0c81d8L, "_free");
        nameFunction(0xff0ee3f0L, "SRM_AllocateMemoryResourceFor1stJob");
        nameFunction(0xff0f1900L, "SRM_FreeMemoryResourceFor1stJob");
        nameFunction(0xff10e63cL, "StartASIFDMAADC");
        nameFunction(0xff10e7f4L, "StartASIFDMADAC");
        nameFunction(0xff10e8ccL, "StopASIFDMADAC");
        nameFunction(0xff10ed70L, "SetNextASIFADCBuffer");
        nameFunction(0xff10ee24L, "SetNextASIFDACBuffer");
        nameFunction(0xff123024L, "prop_register_slave");
        nameFunction(0xff123218L, "_prop_request_change");
        nameFunction(0xff1237d4L, "prop_deliver");
        nameFunction(0xff1238a0L, "_prop_cleanup");
        nameFunction(0xff135fdcL, "LoadCalendarFromRTC");
        nameFunction(0xff136f70L, "_audio_ic_write");
        nameFunction(0xff137028L, "_audio_ic_read");
        nameFunction(0xff137170L, "SetAudioVolumeOut");
        nameFunction(0xff1379d0L, "PowerAudioOutput");
        nameFunction(0xff137a70L, "SetSamplingRate");
        nameFunction(0xff13b758L, "call");
        nameFunction(0xff13c200L, "AllocateMemoryResource");
        nameFunction(0xff13c24cL, "AllocateContinuousMemoryResource");
        nameFunction(0xff13c364L, "FreeMemoryResource");
        nameFunction(0xff290da0L, "_EngDrvOut");
        nameFunction(0xff290e80L, "shamem_read");
        nameFunction(0xff2910fcL, "_engio_write");
        nameFunction(0xff3fdfb4L, "ptp_register_handler");
        nameFunction(0xff9f81d4L, "SetHPTimerNextTick_ROM_source");
        nameFunction(0xff9fecf4L, "task_trampoline_ROM_source");
        nameFunction(0xffa0a7e4L, "get_task_info_by_id_ROM_source");
        nameFunction(0xff0ded24L, "GUI_Control");
        nameFunction(0xff0de950L, "gui_main_task");
        nameFunction(0xff0df38cL, "gui_init_end");
        nameFunction(0xff18b6d4L, "SetGUIRequestMode");
        nameFunction(0xff30e518L, "_FIO_OpenFile");
        nameFunction(0xff30e5d4L, "_FIO_CreateFile");
        nameFunction(0xff30e680L, "_FIO_RemoveFile");
        nameFunction(0xff30e728L, "_FIO_WriteFile");
        nameFunction(0xff30e8a8L, "FIO_SeekSkipFile");
        nameFunction(0xff30e8c8L, "_FIO_ReadFile");
        nameFunction(0xff30e978L, "FIO_CloseFile");
        nameFunction(0xff30ea10L, "_FIO_GetFileSize");
        nameFunction(0xff30f00cL, "_FIO_RenameFile");
        nameFunction(0xff30f1d4L, "_FIO_CreateDirectory");
        nameFunction(0xff30f79cL, "_FIO_FindFirstEx");
        nameFunction(0xff30f890L, "FIO_FindNextEx");
        nameFunction(0xff30f970L, "FIO_FindClose");
    }
}
