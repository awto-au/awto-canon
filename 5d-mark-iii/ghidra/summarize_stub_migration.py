#!/usr/bin/env python3
"""Merge the raw 1.2.3-address audit with verified 1.3.3 symbols."""

import argparse
import csv


MINIMAL_BOOT = {
    "firmware_entry",
    "cstart",
    "bzero32",
    "create_init_task",
    "init_task",
    "DryosDebugMsg",
    "msleep",
    "task_create",
    "task_dispatch_hook",
    "task_trampoline",
    "current_task",
    "_malloc",
    "_free",
    "_AllocateMemory",
    "_FreeMemory",
    "create_named_semaphore",
    "give_semaphore",
    "take_semaphore",
    "take_semaphore_now",
    "_FIO_OpenFile",
    "_FIO_CreateFile",
    "_FIO_ReadFile",
    "_FIO_WriteFile",
    "FIO_CloseFile",
    "_FIO_GetFileSize",
    "GUI_Control",
    "SetGUIRequestMode",
    "gui_main_struct",
    "gui_main_task",
    "gui_init_end",
}


def load_verified(path):
    with open(path, newline="", encoding="utf-8") as source:
        return {row["symbol"]: row for row in csv.DictReader(source)}


def classify(row, verified):
    name = row["name"]
    if name in verified:
        return "verified_133", verified[name]["address"]
    if row["address_space"] == "ram" and int(row["reference_count"]) > 0:
        return "same_ram_target_referenced", "0x" + row["old_address"]
    if row["address_space"] == "ram":
        return "ram_or_global_needs_verification", ""
    if row["address_space"] == "mmio":
        return "mmio_needs_verification", ""
    return "rom_needs_matching", ""


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("audit_csv")
    parser.add_argument("verified_csv")
    parser.add_argument("output_csv")
    args = parser.parse_args()

    verified = load_verified(args.verified_csv)
    with open(args.audit_csv, newline="", encoding="utf-8") as source:
        rows = list(csv.DictReader(source))

    fields = [
        "priority",
        "name",
        "old_123_address",
        "proposed_133_address",
        "migration_status",
        "address_space",
        "reference_count",
        "old_address_status_in_133",
        "containing_133_function",
    ]
    with open(args.output_csv, "w", newline="", encoding="utf-8") as output:
        writer = csv.DictWriter(output, fieldnames=fields)
        writer.writeheader()
        for row in rows:
            status, proposed = classify(row, verified)
            writer.writerow(
                {
                    "priority": "minimal_boot" if row["name"] in MINIMAL_BOOT else "later",
                    "name": row["name"],
                    "old_123_address": "0x" + row["old_address"],
                    "proposed_133_address": proposed,
                    "migration_status": status,
                    "address_space": row["address_space"],
                    "reference_count": row["reference_count"],
                    "old_address_status_in_133": row["status"],
                    "containing_133_function": row["current_function"],
                }
            )


if __name__ == "__main__":
    main()
