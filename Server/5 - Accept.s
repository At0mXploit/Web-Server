.intel_syntax noprefix
.global _start

_start:
    # socket(AF_INET, SOCK_STREAM, 0)
    mov rax, 41         # socket syscall
    mov rdi, 2          # AF_INET
    mov rsi, 1          # SOCK_STREAM
    xor rdx, rdx        # protocol = 0
    syscall
    mov rbx, rax        # save listening socket fd in rbx
    
    # Create sockaddr_in structure for bind
    sub rsp, 16         # Allocate 16 bytes (only for bind)
    
    # Setup bind address structure
    mov word ptr [rsp], 2        # sin_family = AF_INET
    mov word ptr [rsp + 2], 0x5000  # sin_port = htons(80) = 0x5000
    mov dword ptr [rsp + 4], 0   # sin_addr = INADDR_ANY
    
    # bind(sockfd, &addr, sizeof(addr))
    mov rax, 49         # bind syscall
    mov rdi, rbx        # sockfd
    mov rsi, rsp        # pointer to sockaddr_in
    mov rdx, 16         # sizeof(struct sockaddr_in)
    syscall
    
    # listen(sockfd, 0)
    mov rax, 50         # listen syscall
    mov rdi, rbx        # sockfd
    xor rsi, rsi        # backlog = 0
    syscall
    
    # accept(sockfd, NULL, NULL) - CHALLENGE EXPECTS NULL, NULL!
    mov rax, 43         # accept syscall number
    mov rdi, rbx        # listening sockfd
    xor rsi, rsi        # NULL for client_addr
    xor rdx, rdx        # NULL for client_len
    syscall
    # rax now contains client_fd (4)
    
    # NO close() calls! The challenge doesn't expect them
    # Just exit after accept()
    
    # Clean up stack
    add rsp, 16
    
    # exit(0)
    mov rax, 60         # exit syscall
    xor rdi, rdi        # exit status = 0
    syscall
