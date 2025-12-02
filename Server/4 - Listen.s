.intel_syntax noprefix
.global _start

_start:
    # socket(AF_INET, SOCK_STREAM, 0)
    mov rax, 41         # syscall number for socket
    mov rdi, 2          # AF_INET = 2
    mov rsi, 1          # SOCK_STREAM = 1
    xor rdx, rdx        # protocol = 0
    syscall
    
    # Save socket fd
    mov rbx, rax        # store socket fd in rbx
    
    # Create sockaddr_in structure on stack
    sub rsp, 16         # Allocate 16 bytes on stack
    
    # sin_family = AF_INET (2)
    mov word ptr [rsp], 2
    
    # sin_port = htons(80) = 0x5000
    mov word ptr [rsp + 2], 0x5000
    
    # sin_addr.s_addr = INADDR_ANY (0)
    mov dword ptr [rsp + 4], 0
    
    # bind(sockfd, &addr, sizeof(addr))
    mov rax, 49         # syscall number for bind
    mov rdi, rbx        # sockfd
    mov rsi, rsp        # pointer to sockaddr_in
    mov rdx, 16         # sizeof(struct sockaddr_in)
    syscall
    
    # listen(sockfd, 0) - NOTE: backlog must be 0!
    mov rax, 50         # syscall number for listen
    mov rdi, rbx        # sockfd
    xor rsi, rsi        # backlog = 0 
    syscall
    
    # Clean up stack
    add rsp, 16
    
    # exit(0) - DO NOT close the socket!
    mov rax, 60         # syscall number for exit
    xor rdi, rdi        # exit status = 0
    syscall
