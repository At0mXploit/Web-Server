.intel_syntax noprefix
.global _start

.section .rodata
http_response:
    .ascii "HTTP/1.0 200 OK\r\n\r\n"
    http_response_len = . - http_response

.section .text
_start:
    # socket()
    mov rax, 41
    mov rdi, 2
    mov rsi, 1
    xor rdx, rdx
    syscall
    mov rbx, rax        # save listening socket
    
    # bind()
    sub rsp, 1024       # Allocate space for bind struct + read buffer
    mov word ptr [rsp], 2
    mov word ptr [rsp+2], 0x5000
    mov dword ptr [rsp+4], 0
    
    mov rax, 49
    mov rdi, rbx
    mov rsi, rsp
    mov rdx, 16
    syscall
    
    # listen()
    mov rax, 50
    mov rdi, rbx
    xor rsi, rsi
    syscall
    
    # accept()
    mov rax, 43
    mov rdi, rbx
    xor rsi, rsi
    xor rdx, rdx
    syscall
    mov r12, rax        # save client socket
    
    # read(client_fd, buffer, size) - READ THE REQUEST!
    mov rax, 0          # read syscall (0)
    mov rdi, r12        # client fd
    lea rsi, [rsp + 16] # buffer starts at rsp+16 (after bind struct)
    mov rdx, 1024       # read up to 1024 bytes
    syscall
    # rax contains bytes read
    
    # write(client_fd, http_response, 19)
    mov rax, 1          # write syscall
    mov rdi, r12        # client fd
    lea rsi, [http_response]
    mov rdx, http_response_len
    syscall
    
    # close(client_fd) - ONLY CLOSE CLIENT SOCKET
    mov rax, 3
    mov rdi, r12
    syscall
    
    # DO NOT close listening socket! Keep it open.
    # Clean up stack
    add rsp, 1024
    
    # exit(0)
    mov rax, 60
    xor rdi, rdi
    syscall
