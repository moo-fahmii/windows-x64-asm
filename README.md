# Windows x64 Assembly

Windows x64 assembly programs written from scratch as part of my journey
from Linux assembly into Windows internals and malware analysis.

Each program is a standalone .asm file assembled with NASM and linked
with GoLink against Windows system DLLs. No C runtime, no CRT - direct
Win32 API calls only.

## Why Windows assembly

Linux taught me syscalls, the stack, calling conventions. Windows has a
different calling convention (args in RCX/RDX/R8/R9, 32-byte shadow space,
16-byte stack alignment at every call), and the API surface is Win32 DLLs
instead of syscalls.

The goal is fluency in the Win32 ABI at the instruction level - the
foundation for analyzing Windows malware in x64dbg and Ghidra.

## Projects

| # | Project | Demonstrates |
|---|---------|--------------|
| 01 | [msgbox](01-msgbox/) | GUI output via MessageBoxA, 4 register args, shadow space + alignment |
| 02 | [hello-console](02-hello-console/) | Console output via GetStdHandle + WriteConsoleA, 5th arg on stack, handle preservation |
| 03 | [file-write](03-file-write/) | File I/O via CreateFileA + WriteFile + CloseHandle, 7-arg call, INVALID_HANDLE_VALUE check |
| 04 | [process-enum](04-process-enum/) | Process discovery via CreateToolhelp32Snapshot + Process32First/Next, PROCESSENTRY32 struct |

## Environment

- Windows 10/11 (x64)
- NASM 2.16+ or 3.0+
- GoLink (linker)
- x64dbg (debugger)
- Assembly syntax: Intel (NASM default - same syntax as Linux NASM)

## Build any project

    cd 01-msgbox
    nasm -f win64 msgbox.asm -o msgbox.obj
    GoLink /entry:_start msgbox.obj kernel32.dll user32.dll
    msgbox.exe

Or with /console for console apps:

    nasm -f win64 hello_console.asm -o hello_console.obj
    GoLink /entry:_start /console hello_console.obj kernel32.dll
    hello_console.exe

## Key concepts covered

- Windows x64 ABI: args 1-4 in RCX, RDX, R8, R9; args 5+ on stack at [rsp+32], [rsp+40], ...
- Shadow space: 32 bytes reserved before every call
- Stack alignment: RSP % 16 == 8 at function entry, RSP % 16 == 0 before every call
- Handle returns: CreateFileA returns INVALID_HANDLE_VALUE (-1) on failure, not NULL
- Callee-saved registers: RBX, RBP, RDI, RSI, R12-R15 preserved across calls
- BOOL returns: Process32First/Next return 32-bit BOOL, check with test eax, eax
- DLL linking: GoLink takes DLL names directly (not -lfoo like Linux)

## Notes

- _start is the entry point - the Windows loader calls it directly
- Every _start ends in ExitProcess, never ret (no return address on the stack)
- RDI and RSI are callee-saved on Windows - opposite of Linux SysV
- All strings are null-terminated (db ..., 0) because Win32 APIs expect C strings

## License

MIT