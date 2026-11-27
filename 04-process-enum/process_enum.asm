default rel

extern WriteConsoleA
extern CreateToolhelp32Snapshot
extern Process32Next
extern Process32First
extern CloseHandle
extern GetStdHandle
extern ExitProcess

section .data
 newline: db 13,10

section .bss
 pe32: resb 304   ; PROCESSENTRY32 structure
 written: resq 1

section .text
global _start

_start:
   mov rcx, -11    ;STD_OUTPUT_HANDLE
   sub rsp, 40
   call GetStdHandle
   add rsp, 40
   mov rbx, rax   ; saving the handle in rbx 
   
   mov rcx, 0x00000002  ;TH32CS_SNAPPROCESS
   xor rdx, rdx   ; all proc
   sub rsp, 40
   call CreateToolhelp32Snapshot
   add rsp, 40
   cmp rax, -1   ; cheacking if the ret handle failed
   je .failedh
   mov r12, rax

   lea rax, [pe32]
   mov dword[rax], 304    ; setting pe32 dwsize to 304 before calling Process32First or it will fail
  
  mov rcx, r12    ; handle from createtool32
  lea rdx, [pe32]
  sub rsp, 40
  call Process32First
  add rsp, 40
  test rax, rax
  jz .exit    ; no processes

.printprocname:
  lea rdi, [pe32 + 0x2c]     ; 0x2c is the offset in pe32 struct that contain the name 
  xor rcx, rcx    ; setting the reg for the loop 

.looplen:
  cmp byte[rdi + rcx], 0
  je .havelen
  inc rcx
  jmp .looplen

.havelen:
  mov rdx, rdi
  mov r8, rcx
  mov rcx, rbx
  lea r9, [written]
  sub rsp, 40
  mov qword[rsp + 32], 0
  call WriteConsoleA
  add rsp, 40
  
  mov rcx, rbx    ; printing the newline
  lea rdx, [newline]
  mov r8, 2
  lea r9, [written]
  sub rsp, 40
  mov qword[rsp + 32], 0
  call WriteConsoleA
  add rsp, 40

  mov rcx, r12
  lea rdx, [pe32]
  sub rsp, 40
  call Process32Next
  add rsp, 40
  test rax, rax
  jnz .printprocname

.exit:
  mov rcx, r12
  sub rsp, 40
  call CloseHandle
  add rsp, 40
  xor rcx, rcx
  sub rsp, 40
  call ExitProcess
  add rsp, 40

.failedh:
  mov rcx, 1
  sub rsp, 40
  call ExitProcess
  add rsp, 40

 
  

  
    