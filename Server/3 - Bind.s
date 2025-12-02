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
    
    # Create sockaddr_in structure on stack
    # struct sockaddr_in {
    #     sa_family_t    sin_family;  // 2 bytes
    #     in_port_t      sin_port;    // 2 bytes  
    #     struct in_addr sin_addr;    // 4 bytes
    #     char           sin_zero[8]; // 8 bytes padding
    # };
    sub rsp, 16         # Allocate 16 bytes on stack
    
    # sin_family = AF_INET (2)
    mov word ptr [rsp], 2
    
    # sin_port = htons(80) = 0x5000 (80 = 0x0050, big-endian = 0x5000)
    mov word ptr [rsp + 2], 0x5000
    
    # sin_addr.s_addr = INADDR_ANY (0)
    mov dword ptr [rsp + 4], 0
    
    # sin_zero[8] padding (already zero from allocation)
    
    # bind(sockfd, &addr, sizeof(addr))
    mov rax, 49         # syscall number for bind
    mov rdi, rbx        # sockfd
    mov rsi, rsp        # pointer to sockaddr_in structure
    mov rdx, 16         # sizeof(struct sockaddr_in) = 16
    syscall
    
    # Clean up stack
    add rsp, 16
    
    # close(socket_fd)
    mov rax, 3          # syscall number for close
    mov rdi, rbx        # socket fd to close
    syscall
    
    # exit(0)
    mov rax, 60         # syscall number for exit
    mov rdi, 0          # exit status = 0 (success)
    syscall
