.intel_syntax noprefix
.global _start

_start:
    # socket(AF_INET, SOCK_STREAM, 0)
    mov rax, 41         # syscall number for socket
    mov rdi, 2          # AF_INET = 2
    mov rsi, 1          # SOCK_STREAM = 1
    mov rdx, 0          # protocol = 0
    syscall
    
    # Save socket fd
    mov rbx, rax        # store socket fd in rbx
    
    # close(socket_fd)
    mov rax, 3          # syscall number for close
    mov rdi, rbx        # socket fd to close
    syscall
    
    # exit(0)
    mov rax, 60         # syscall number for exit
    mov rdi, 0          # exit status = 0 (success)
    syscall
