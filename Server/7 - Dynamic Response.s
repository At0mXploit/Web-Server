.intel_syntax noprefix
.global _start

.section .rodata
http_headers: .ascii "HTTP/1.0 200 OK\r\n\r\n"
headers_len = . - http_headers

.section .text

_start:
    # socket()
    mov rax, 41
    mov rdi, 2
    mov rsi, 1
    xor rdx, rdx
    syscall
    mov rbx, rax        # listening socket
    
    # bind()
    sub rsp, 8192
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
    mov r12, rax        # client socket
    
    # read request
    mov rax, 0
    mov rdi, r12
    lea rsi, [rsp+16]
    mov rdx, 4096
    syscall
    
    # Parse filename - request: "GET /tmp/tmpugjs2ebr HTTP/1.1"
    lea rdi, [rsp+16]   # start of buffer
    add rdi, 4          # skip "GET "
    mov r14, rdi        # start of path (starts with '/')
    
find_space:
    cmp byte ptr [rdi], 0x20    # space
    je found_space
    cmp byte ptr [rdi], 0x0D    # \r
    je found_space
    inc rdi
    jmp find_space

found_space:
    mov byte ptr [rdi], 0       # null-terminate
    
    # DO NOT skip the leading '/' - the full path is needed!
    # r14 already points to "/tmp/tmpugjs2ebr"
    
    # open file (O_RDONLY = 0)
    mov rax, 2          # open syscall
    mov rdi, r14        # filename (WITH leading '/')
    xor rsi, rsi        # O_RDONLY = 0
    xor rdx, rdx        # mode = 0
    syscall
    mov r15, rax        # save file fd (should be 5)
    
    # read file content
    mov rax, 0          # read
    mov rdi, r15        # file fd
    lea rsi, [rsp+4096] # buffer at rsp+4096
    mov rdx, 4096       # read up to 4096 bytes
    syscall
    mov r13, rax        # save bytes read
    
    # close file
    mov rax, 3          # close
    mov rdi, r15        # file fd
    syscall
    
    # send HTTP headers
    mov rax, 1          # write
    mov rdi, r12        # client fd
    lea rsi, [http_headers]
    mov rdx, headers_len
    syscall
    
    # send file content
    mov rax, 1          # write
    mov rdi, r12        # client fd
    lea rsi, [rsp+4096] # buffer with file content
    mov rdx, r13        # bytes to write (bytes read earlier)
    syscall
    
    # close client socket
    mov rax, 3          # close
    mov rdi, r12        # client fd
    syscall
    
    # exit
    add rsp, 8192
    mov rax, 60         # exit
    xor rdi, rdi        # exit code 0
    syscall
