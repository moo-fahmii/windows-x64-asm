default rel

extern CreateFileA
extern ExitProcess
extern WriteFile
extern CloseHandle

section .data
 filename: db "C:\asm\output.txt",0
 filevalue: db "Written by moo-fahmii with x64 asm",13,10
 f_len equ $ - filevalue

section .bss
 written: resq 1

section .text
 global _start

_start:
   lea rcx, [filename]
   mov rdx, 0x40000000   ; write
   xor r8, r8  ; no sharing
   xor r9, r9  ; default
   sub rsp, 72   ; 32 shadow + 24 stack args + 8 align
   mov qword[rsp + 32], 2   ; 5th arg: CREATE_ALWAYS
   mov qword[rsp + 40], 0x80    ; 6th: FILE_ATTRIBUTE_NORMAL
   mov qword[rsp + 48], 0       ; handle = null
   call CreateFileA
   add rsp, 72
   
   mov rbx, rax   ; saving the ret handle 
   cmp rbx, -1   ; checking if it a valid handle
   je .fail
   mov rcx, rbx
   lea rdx, [filevalue]
   mov r8, f_len
   lea r9, [written]
   sub rsp, 40
   mov qword[rsp + 32], 0 ; 5th arg
   call WriteFile 
   add rsp, 40
   
   mov rcx, rbx   ; the handle
   sub rsp, 40
   call CloseHandle
   add rsp, 40
   cmp rax, 0   ; the ret value on succes is non zero
   je .fail
   xor rcx, rcx
   sub rsp, 40
   call ExitProcess
   add rsp, 40

.fail:
   mov rcx, 1
   sub rsp, 40
   call ExitProcess
   add rsp, 40
   
   
   
  
   
