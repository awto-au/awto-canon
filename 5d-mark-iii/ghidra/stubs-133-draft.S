/* ANALYSIS DRAFT ONLY: not approved for loading on a camera. */
/* Generated from 5D3.123 with unverified declarations disabled. */
/** \file
 * Entry points into the firmware image.
 *
 * These are the functions that we can call from our tasks
 * in the Canon 1.3.3 firmware for the 5D Mark III.
 *
 */
/*
 * Copyright (C) 2014 Magic Lantern Team
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License
 * as published by the Free Software Foundation; either version 2
 * of the License, or (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the
 * Free Software Foundation, Inc.,
 * 51 Franklin Street, Fifth Floor,
 * Boston, MA  02110-1301, USA.
 */

#include <stub.h>

.text

/**
 * Updating stubs.S for new firmware versions:
 * - Load both the old and new ROM dumps into ARMu.exe
 * - Find NSTUB value in old ROM
 * - Find equivalent value in new ROM
 * - Update stubs.S with new value
 *
 * Types of NSTUB values and how to find them:
 * 0xFFnnnnnn - ROM address. Go to address in old ROM then find the matching ARM assembly code in new ROM to find the new value.
 * 0xnnnnn    - Data address. Search the operands column for =0xnnnnn then find the same region in new ROM to find the new value.
 * 0x000nnnnn - System routine. Search operands column for sub_0nnnnn then find the same region in new ROM to find the new value (do these ever change?).
 */

// some functions are copied to RAM at around FF0C011C; they have to be called from RAM...
//#define RAM_OFFSET 0xFF9F07C0  // = 0xFF9F20C0 - 0x1900


/** Startup **/
NSTUB(MAIN_FIRMWARE_ADDR, firmware_entry)
NSTUB(0xFF0C1CA0, cstart) /* verified 5D3.133 */
NSTUB(0x0001C448, bzero32) /* verified 5D3.133 */
NSTUB(0x00002EB8, create_init_task) /* verified 5D3.133 */
NSTUB(0xFF0C52A0, init_task) /* verified 5D3.133 */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0x46910): NSTUB(0x46910, additional_version) */                      // GuiDataStorage

/** File I/O **/
NSTUB(0xFF30E978, FIO_CloseFile) /* verified 5D3.133 */
NSTUB(0xFF30F970, FIO_FindClose) /* verified 5D3.133 */                           // proper name: FindClose
NSTUB(0xFF30F890, FIO_FindNextEx) /* verified 5D3.133 */
NSTUB(0xFF30E8C8, _FIO_ReadFile) /* verified 5D3.133 */
NSTUB(0xFF30E8A8, FIO_SeekSkipFile) /* verified 5D3.133 */
NSTUB(0xFF30E728, _FIO_WriteFile) /* verified 5D3.133 */
NSTUB(0xFF30F1D4, _FIO_CreateDirectory) /* verified 5D3.133 */
NSTUB(0xFF30E5D4, _FIO_CreateFile) /* verified 5D3.133 */
NSTUB(0xFF30F79C, _FIO_FindFirstEx) /* verified 5D3.133 */
NSTUB(0xFF30EA10, _FIO_GetFileSize) /* verified 5D3.133 */
NSTUB(0xFF30E518, _FIO_OpenFile) /* verified 5D3.133 */
NSTUB(0xFF30E680, _FIO_RemoveFile) /* verified 5D3.133 */
// NSTUB(    ???, _FIO_RenameFile)                          /* present on 60D.111, 6D.113, 700D.111, 600D.102, 650D.104, 550D.109, 1100D.105, EOSM.202 */

/** GUI **/
NSTUB(0x00024120, gui_main_struct) /* verified 5D3.133 */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0x321C8): NSTUB(0x321C8, gui_task_list) */
NSTUB(0xFF0DED24, GUI_Control) /* verified 5D3.133 */
NSTUB(0xFF18B6D4, SetGUIRequestMode) /* verified 5D3.133 */
NSTUB(0xFF0DF38C, gui_init_end) /* verified 5D3.133 */
NSTUB(0xFF0DE950, gui_main_task) /* verified 5D3.133 */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF1A7BBC): NSTUB(0xFF1A7BBC, gui_massive_event_loop) */
// NSTUB(0xFF0DEED8, GUI_ChangeMode)
// NSTUB(    ???,  GUI_SetLvMode)                           /* present on 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  GUI_SetMovieSize_a)                      /* present on 50D.109 */
// NSTUB(    ???,  GUI_SetMovieSize_b)                      /* present on 50D.109 */
// NSTUB(    ???,  Gui_SetSoundRecord)                      /* present on 6D.113, 5D2.212 */

/** ASIF **/
NSTUB(0xFF1379D0, PowerAudioOutput) /* verified 5D3.133 */
NSTUB(0xFF137170, SetAudioVolumeOut) /* verified 5D3.133 */
NSTUB(0xFF10ED70, SetNextASIFADCBuffer) /* verified 5D3.133 */
NSTUB(0xFF10EE24, SetNextASIFDACBuffer) /* verified 5D3.133 */
NSTUB(0xFF137A70, SetSamplingRate) /* verified 5D3.133 */
NSTUB(0xFF10E63C, StartASIFDMAADC) /* verified 5D3.133 */
NSTUB(0xFF10E7F4, StartASIFDMADAC) /* verified 5D3.133 */
NSTUB(0xFF10E8CC, StopASIFDMADAC) /* verified 5D3.133 */
// NSTUB(    ???,  PowerMicAmp)                             /* present on 650D.104, EOSM.202, 700D.113 */
// NSTUB(    ???,  SetASIFMode)                             /* present on 6D.116, 700D.114 */
// NSTUB(    ???,  SetAudioVolumeIn)                        /* present on 6D.113 */
// NSTUB(    ???,  SoundDevActiveIn)                        /* present on 7D.203, 6D.113, 700D.111, 650D.104, EOSM.202 */
// NSTUB(    ???,  SoundDevShutDownIn)                      /* present on 7D.203, 6D.113, 700D.111, 650D.104, EOSM.202 */
// NSTUB(0xFF10E7B0,  StopASIFDMAADC)                       /* causes mlv_snd to crash */

/** Audio **/
NSTUB(0xFF137028, _audio_ic_read) /* verified 5D3.133 */
NSTUB(0xFF136F70, _audio_ic_write) /* verified 5D3.133 */                          // str:Reg_0x_02X_Data_04x
// NSTUB(    ???, _audio_ic_write_bulk)                     /* present on 6D.116 */
// NSTUB(    ???,  audio_thresholds)                        /* present on 7D.203, 60D.111, 6D.113, 700D.111, 5D2.212, 600D.102, 650D.104, 550D.109, 1100D.105, EOSM.202 */
// NSTUB(    ???,  sounddev)                                /* present on 7D.203, 500D.111, 60D.111, 6D.113, 700D.111, 5D2.212, 600D.102, 650D.104, 550D.109, 1100D.105, EOSM.202 */
// NSTUB(    ???,  sounddev_active_in)                      /* present on 7D.203, 500D.111, 60D.111, 700D.111, 5D2.212, 600D.102, 650D.104, 550D.109, 1100D.105 */
// NSTUB(    ???,  sounddev_task)                           /* present on 7D.203, 500D.111, 60D.111, 6D.113, 700D.111, 5D2.212, 600D.102, 650D.104, 550D.109, 1100D.105, EOSM.202 */

/** Bitmap **/
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0x41510): NSTUB(0x41510, LCD_Palette) */                             // TerminateBitmapDisplayDevice
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0x42D10): NSTUB(0x42D10, bmp_vram_info) */                           // SetBitmapVramAddress - as in 60D

/** CFN **/
// NSTUB(    ???,  GUI_GetCFnForTab4)                       /* present on 7D.203 */
// NSTUB(    ???,  GUI_SetCFnForTab4)                       /* present on 7D.203 */
// NSTUB(    ???,  GetCFnData)                              /* present on 7D.203, 500D.111, 60D.111, 6D.113, 50D.109, 700D.111, 5D2.212, 600D.102, 650D.104, 550D.109, 1100D.105, EOSM.202 */
// NSTUB(    ???,  SetCFnData)                              /* present on 7D.203, 500D.111, 60D.111, 6D.113, 50D.109, 700D.111, 5D2.212, 600D.102, 650D.104, 550D.109, 1100D.105, EOSM.202 */

/** Camera interface? **/
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xC0220000): NSTUB(0xC0220000, camera_engine) */                           // HDMIDetectISR

/** DMA **/
// NSTUB(0xc708, dma_memcpy)

/** Debug messages **/
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0x24A70): NSTUB(0x24A70, dm_names) */
NSTUB(    0x5B90,  DryosDebugMsg) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0x5EF8,  dm_set_store_level) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0x5E90,  dm_set_print_level) /* unchanged RAM target; referenced by 5D3.133 ROM */

/** Dialog API **/
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF456524): NSTUB(0xFF456524, dialog_redraw) */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF35921C): NSTUB(0xFF35921C, dialog_set_property_str) */

/** Dialog handlers **/
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF626EA0): NSTUB(0xFF626EA0, ErrCardForLVApp_handler) */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF4A7318): NSTUB(0xFF4A7318, ErrForCamera_handler) */                    // ERR70, ERR80 etc (DlgErrForCamera.c, AJ_DIALOG.HANDLER_DlgErrForCamera.c)
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF4B62E0): NSTUB(0xFF4B62E0, HideUnaviFeedBack_maybe) */                 // look for StartUnaviFeedBackTimer
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF4BA780): NSTUB(0xFF4BA780, LiveViewApp_handler) */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF663CE8): NSTUB(0xFF663CE8, LiveViewLevelApp_handler) */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF62E43C): NSTUB(0xFF62E43C, LiveViewWbApp_handler) */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF36DEB8): NSTUB(0xFF36DEB8, PlayMain_handler) */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF4D6494): NSTUB(0xFF4D6494, PlayMovieGuideApp_handler) */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF4C13A4): NSTUB(0xFF4C13A4, ShootOlcApp_handler) */                     // AJ_DIALOG.HANDLER_DlgShootOlcInfo.c
// NSTUB(0xFF4BB360, LiveViewApp_handler_BL_JudgeBottomInfoDispTimerState)   // Address looks wrong
// NSTUB(0xFF4BC718, LiveViewApp_handler_end) // start of next function
// NSTUB(    ???,  LiveViewShutterApp_handler)              /* present on 6D.113, 700D.111, 650D.104, EOSM.202 */
// NSTUB(    ???,  LiveViewWifiApp_handler)                 /* present on 6D.113 */
// NSTUB(    ???,  StartPlayProtectGuideApp)                /* present on 7D.203, 5D2.212 */
// NSTUB(    ???,  StopPlayProtectGuideApp)                 /* present on 7D.203, 5D2.212 */

/** Display **/
// NSTUB(    ???,  MirrorDisplay)                           /* present on 60D.111, 700D.111, 600D.102, 650D.104, 550D.109, 1100D.105 */
// NSTUB(    ???,  NormalDisplay)                           /* present on 60D.111, 700D.111, 600D.102, 650D.104, 550D.109, 1100D.105 */
// NSTUB(    ???,  ReverseDisplay)                          /* present on 60D.111, 700D.111, 600D.102, 650D.104, 550D.109, 1100D.105 */

/** EDMAC **/
NSTUB(   0x12A5C,  AbortEDmac) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x12768,  ConnectReadEDmac) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x126A4,  ConnectWriteEDmac) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x12BE4,  RegisterEDmacAbortCBR) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x12AFC,  RegisterEDmacCompleteCBR) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x12C78,  RegisterEDmacPopCBR) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x125F8,  SetEDmac) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x12910,  StartEDmac) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x12C20,  UnregisterEDmacAbortCBR) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x12B38,  UnregisterEDmacCompleteCBR) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x12CB4,  UnregisterEDmacPopCBR) /* unchanged RAM target; referenced by 5D3.133 ROM */

/** Electronic Level **/
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF2763A4): NSTUB(0xFF2763A4, GUI_SetRollingPitchingLevelStatus) */       // RequestRollingPitching - no side effects :)

/** Engio **/
NSTUB(0xFF290DA0, _EngDrvOut) /* verified 5D3.133 */                               // AJ_EngDrvOut_1xVar_to_ShadowStruct
NSTUB(0xFF2910FC, _engio_write) /* verified 5D3.133 */
NSTUB(0xFF290E80, shamem_read) /* verified 5D3.133 */                             // AJ_0x8FB0_engio_struct_n_R0_manipulation_to_get_ptr
// NSTUB(    ???,  EngDrvOut)                               /* present on 7D_MASTER.203 */

/** Eventprocs (call by name) **/
NSTUB(0xFF13B758, call) /* verified 5D3.133 */

/** Events **/
// NSTUB(    ???,  TryPostEvent)                            /* present on 6D.113, 700D.111, 650D.104, EOSM.202 */
// NSTUB(    ???,  TryPostEvent_end)                        /* present on 6D.113, 700D.111, 650D.104, EOSM.202 */
// NSTUB(    ???,  TryPostStageEvent)                       /* present on 6D.113, 700D.111, 650D.104, EOSM.202 */
// NSTUB(    ???,  TryPostStageEvent_end)                   /* present on 6D.113, 700D.111, 650D.104, EOSM.202 */

/** ExMem **/
NSTUB(    0xB100,  AddMemoryChunk) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(0xFF13C24C, AllocateContinuousMemoryResource) /* verified 5D3.133 */        // m_pfContAllocMemoryCBR
NSTUB(0xFF13C200, AllocateMemoryResource) /* verified 5D3.133 */                  // m_pfAllocMemoryCBR
NSTUB(    0xA604,  CreateMemoryChunk) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0xAE24,  CreateMemorySuite) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0xAC1C,  DeleteMemorySuite) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(0xFF13C364, FreeMemoryResource) /* verified 5D3.133 */                      // m_pfFreeMemoryCBR
NSTUB(    0xB1D0,  GetFirstChunkFromSuite) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0xABA8,  GetMemoryAddressOfMemoryChunk) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0xB96C,  GetNextMemoryChunk) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(0xFF0EE3F0, SRM_AllocateMemoryResourceFor1stJob) /* verified 5D3.133 */
NSTUB(0xFF0F1900, SRM_FreeMemoryResourceFor1stJob) /* verified 5D3.133 */

/** GUI for old cameras **/
// NSTUB(    ???,  gui_change_lcd_state_post)               /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  gui_change_mode)                         /* present on 7D.203, 500D.111, 50D.109, 5D2.212, 600D.102, 550D.109, 1100D.105 */
// NSTUB(    ???,  gui_change_shoot_type_post)              /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  gui_init_event)                          /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  gui_local_post)                          /* present on 7D.203, 500D.111, 50D.109, 5D2.212, 600D.102, 550D.109, 1100D.105 */
// NSTUB(    ???,  gui_other_post)                          /* present on 7D.203, 500D.111, 50D.109, 5D2.212, 600D.102, 550D.109, 1100D.105 */
// NSTUB(    ???,  gui_post_10000085)                       /* present on 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  gui_timer_something)                     /* present on 7D.203, 500D.111, 50D.109, 5D2.212 */
// NSTUB(    ???,  gui_timer_struct)                        /* present on 7D.203, 500D.111, 60D.111, 50D.109, 5D2.212, 600D.102, 550D.109, 1100D.105 */

/** GUI timers **/
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF4AEDDC): NSTUB(0xFF4AEDDC, CancelDateTimer) */                         // Look for "CancelDateTimer" or "StopDateTimer" (7D)
NSTUB(    0xD980,  CancelTimer) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0x7218,  SetHPTimerAfterNow) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(0x00007308, SetHPTimerNextTick) /* verified 5D3.133 */
NSTUB(    0xD780,  SetTimerAfter) /* unchanged RAM target; referenced by 5D3.133 ROM */

/** H264 Encoder **/
// NSTUB(    ???,  mvrFixQScale)                            /* present on 7D.203, 500D.111, 60D.111, 50D.109, 700D.111, 5D2.212, 600D.102, 650D.104, 550D.109, 1100D.105, EOSM.202 */
// NSTUB(    ???,  mvrSetDefQScale)                         /* present on 7D.203, 500D.111, 60D.111, 50D.109, 700D.111, 5D2.212, 600D.102, 650D.104, 550D.109, 1100D.105, EOSM.202 */
// NSTUB(    ???,  mvrSetFullHDOptSize)                     /* present on 500D.111, 50D.109, 600D.102, 550D.109, 1100D.105 */
// NSTUB(    ???,  mvrSetGopOptSizeFULLHD)                  /* present on 600D.102, 550D.109, 1100D.105 */
// NSTUB(    ???,  mvr_config)                              /* present on 7D.203, 500D.111, 60D.111, 6D.113, 50D.109, 700D.111, 5D2.212, 600D.102, 650D.104, 550D.109, 1100D.105, EOSM.202 */

/** Interrupts **/
NSTUB(0x00023D0C, post_isr_hook) /* verified 5D3.133 */
NSTUB(0x00023D08, pre_isr_hook) /* verified 5D3.133 */
// NSTUB(    ???,  isr_table_handler)                       /* present on 7D_MASTER.203 */
// NSTUB(    ???,  isr_table_param)                         /* present on 7D_MASTER.203 */

/** LCD Sensor **/
// NSTUB(    ???,  DispSensorStart)                         /* present on 500D.111, 50D.109, 700D.111, 5D2.212, 600D.102, 650D.104, 550D.109 */

/** Making the card bootable **/
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0x36184): NSTUB(0x36184, cf_device_ptr) */                           // cf_device is at MEM(MEM(0x36184) + 0x10)
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0x39960): NSTUB(0x39960, sd_device) */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF5C5E0C): NSTUB(0xFF5C5E0C, fsuDecodePartitionTable) */                 // AJ_fsuGetPart_related
// NSTUB(    ???,  cf_device)                               /* present on 7D.203, 500D.111, 60D.111, 50D.109, 5D2.212, 550D.109, 1100D.105 */

/** Memory allocation **/
NSTUB(    0x9740,  GetMemoryInformation) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0x96EC,  GetSizeOfMaxRegion)         // AJ_FC_sys_free_p2 /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0x99A0, _AllocateMemory) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0x9D3C, _FreeMemory) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x17F9C, _alloc_dma_memory) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(0xFF0C81D8, _free) /* verified 5D3.133 */                                    // see "can't malloc"
NSTUB(   0x17FD0, _free_dma_memory) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(0xFF0C8180, _malloc) /* verified 5D3.133 */
// NSTUB(    ???,  free_dma_memory)                         /* present on 7D_MASTER.203 */

/** Message queues **/
NSTUB(   0x148AC,  msg_queue_count) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0xC1BC,  msg_queue_create) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x1486C,  msg_queue_post) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x14680,  msg_queue_receive) /* unchanged RAM target; referenced by 5D3.133 ROM */

/** PTP **/
NSTUB(0xFF3FDFB4, ptp_register_handler) /* verified 5D3.133 */
// NSTUB(    ???,  ptpPropSetUILock)                        /* present on 700D.111, 650D.104 */

/** Properties **/
///NSTUB(0xFF124E4C,  PROPAD_GetPropertyData)
NSTUB(0xFF1238A0, _prop_cleanup) /* verified 5D3.133 */
NSTUB(0xFF123218, _prop_request_change) /* verified 5D3.133 */
NSTUB(0xFF1237D4, prop_deliver) /* verified 5D3.133 */
NSTUB(0xFF123024, prop_register_slave) /* verified 5D3.133 */
// NSTUB(    ???,  prop_unregister_slave)                   /* present on 7D.203 */

/** RPC (for 7D) **/
// NSTUB(    ???,  BulkInIPCTransfer)                       /* present on 7D.203 */
// NSTUB(    ???,  BulkOutIPCTransfer)                      /* present on 7D.203 */
// NSTUB(    ???,  QuickOutIPCTransfer)                     /* present on 7D.203 */
// NSTUB(    ???,  RegisterRPCHandler)                      /* present on 7D.203, 7D_MASTER.203 */
// NSTUB(    ???,  RequestRPC)                              /* present on 7D.203, 7D_MASTER.203 */

/** Recursive locks **/
NSTUB(   0x149B8,  AcquireRecursiveLock)       // AJ_KernelDry_KerRLock.c /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0xC3A4,  CreateRecursiveLock) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(   0x14ACC,  ReleaseRecursiveLock)       // AJ_KernelDry_KerRLock.c_p2 /* unchanged RAM target; referenced by 5D3.133 ROM */

/** ResLock **/
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF294EF0): NSTUB(0xFF294EF0, CreateResLockEntry) */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF2953B8): NSTUB(0xFF2953B8, LockEngineResources) */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF29555C): NSTUB(0xFF29555C, UnLockEngineResources) */

/** Semaphores **/
NSTUB(    0x8420,  create_named_semaphore) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0x866C,  give_semaphore) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0x8580,  take_semaphore) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(    0x8528,  take_semaphore_now) /* unchanged RAM target; referenced by 5D3.133 ROM */

/** Task info **/
NSTUB(0x00025024, task_max) /* verified 5D3.133 */
NSTUB(0x00019918, get_task_info_by_id) /* verified 5D3.133 */            // AJ_task_trampoline_related_p10
NSTUB(0x00023E14, current_task) /* verified 5D3.133 */
NSTUB(0x00000674, current_interrupt) /* verified 5D3.133 */                       // in interrupt handler (0x18), where MEM(C0201004) is stored

/** Task sleep **/
NSTUB(    0x8A5C,  msleep) /* unchanged RAM target; referenced by 5D3.133 ROM */

/** Tasks **/
NSTUB(0x00023D00, task_dispatch_hook) /* verified 5D3.133 */
NSTUB(    0x8B10,  task_create) /* unchanged RAM target; referenced by 5D3.133 ROM */
NSTUB(0x0000DE28, task_trampoline) /* verified 5D3.133 */
// NSTUB(    ???,  current_task_ctx)                        /* present on 7D.203 */
// NSTUB(    ???,  next_task_ctx)                           /* present on 7D.203 */

/** Misc **/
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0xFF48B788): NSTUB(0xFF48B788, FSUunMountDevice) */
NSTUB(0xFF135FDC, LoadCalendarFromRTC) /* verified 5D3.133 */
NSTUB(   0x15FF4,  vsnprintf) /* unchanged RAM target; referenced by 5D3.133 ROM */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0x23F4C): NSTUB(0x23F4C, terminateShutdown_save_settings) */
/* UNRESOLVED 5D3.133 (old 1.2.3 value 0x23F50): NSTUB(0x23F50, terminateAbort_save_settings) */
// NSTUB(    ???,  EnableImagePhysicalScreenParameter)      /* present on 7D.203, 50D.109, 5D2.212 */
// NSTUB(    ???,  PtpDps_remote_release_SW1_SW2_worker)    /* present on 7D.203, 5D2.212 */
// NSTUB(    ???,  lv_path_struct)                          /* present on 60D.111, 600D.102, 550D.109, 1100D.105 */
// NSTUB(    ???,  memcpy)                                  /* present on 7D_MASTER.203 */

/** Unused stubs or porting notes **/
///NSTUB(0xFF4557F8,  CreateDialogBox)
///NSTUB(0xFF4547C8,  DeleteDialogBox)
///NSTUB(0xFF182B34, ENCODE_StartEncodeJpeg)
///NSTUB(0xFF30E744,  FIO_SeekFile)
///NSTUB(0xFF1A0448, GUI_GetFirmVersion)
///NSTUB(0xFF197C40, GUI_SetRollingPitchingLevelStatus_bad) // has side effects
///NSTUB(0xaf90, GetNumberOfChunks)
///NSTUB(0xab48, GetRemainOfMemoryChunk)
///NSTUB(0xab78, GetSizeOfMemoryChunk)
///NSTUB(0xaeb0, GetSizeOfMemorySuite)
///NSTUB(0xFF2F82DC, MuteOff_0)
///NSTUB(0xFF2F8284, MuteOn_0)
///NSTUB(0xFF106074, PD_RemoteRelease)
///NSTUB(0xFF1239F4,  PROP_GetMulticastProperty)
///NSTUB(0xFF581088,  PackMem_PopEDmacForMemorySuite)
///NSTUB(0xFF581158,  PackMem_RegisterEDmacCompleteCBRForMemorySuite)
///NSTUB(0xFF5811F4,  PackMem_RegisterEDmacPopCBRForMemorySuite)
///NSTUB(0xFF580E6C,  PackMem_SetEDmacForMemorySuite)
///NSTUB(0xFF580F80,  PackMem_StartEDmac)
///NSTUB(0x00012B38, PopEDmac1)
///NSTUB(0x12aa4,  PopEDmac2)
///NSTUB(0xFF475F70,  RedrawDisplay)
///NSTUB(0xFF12D838, SetBitmapVramAddress)
///NSTUB(0xFF1239F4, _prop_get_value)                          // unsafe
///NSTUB(0xFF6B64C0, cfReadBlk)
///NSTUB(0xFF0C1174,  cli_save)
///NSTUB(0xFF144B00, copy_malloc_info_maybe)
///NSTUB(0xFF45359C, ctrlman_dispatch_event)
///NSTUB(0x5e90,  dm_set_print_level)
///NSTUB(0xFF4536EC, gui_task_create)
///NSTUB(0xFF453818, gui_task_destroy)
///NSTUB(0xFF13B6F4, register_func)
///NSTUB(0xFF6BC848, sdReadBlk)
///NSTUB(0xFF0C1188,  sei_restore)
