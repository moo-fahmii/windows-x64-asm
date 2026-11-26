default rel

extern GetStdHandle
extern WriteConsoleA
extern ExitProcess

section .data
 msg: db "Hello from Windows console!",13,10 ; \r\n
 msg_len equ $ - msg

section .bss
 written: resq 1 ; reserve quad-word

section .text
 global _start

_start:
   mov rcx, -11   ;   STD_OUTPUT_HANDLE = -11
   sub rsp, 40
   call GetStdHandle
   add rsp, 40
   mov rbx, rax   ; save handle in callee-saved reg

   mov rcx, rbx   
   lea rdx, [msg]
   mov r8, msg_len
   lea r9, [written]
   mov qword [rsp + 32], 0
   call WriteConsoleA
   add rsp, 40

   xor rcx, rcx
   sub rsp, 40
   call ExitProcess
   add rsp, 40
   
 