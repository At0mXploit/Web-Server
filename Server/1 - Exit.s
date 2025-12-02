.intel_syntax noprefix
.global _start

_start:
    mov rax, 60     # syscall number for exit (60 on x86-64)
    mov rdi, 0      # exit status (0 = success)
    syscall         # invoke the syscall
