default rel

extern MessageBoxA
extern ExitProcess

section .data
    title:  db "First Windows ASM", 0
    body:   db "Hello from x64 assembly!", 0

section .text
    global _start

_start:
    xor  rcx, rcx
    lea  rdx, [body]
    lea  r8,  [title]
    xor  r9,  r9

    sub  rsp, 40
    call MessageBoxA
    add  rsp, 40

    xor  rcx, rcx
    sub  rsp, 40
    call ExitProcess
    add  rsp, 40