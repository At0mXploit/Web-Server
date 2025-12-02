.intel_syntax noprefix
.global _start

.section .rodata
headers: .ascii "HTTP/1.0 200 OK\r\n\r\n"
hdr_len = . - headers

.section .text
_start:
    # Setup server
    mov rax, 41
    mov rdi, 2
    mov rsi, 1
    xor rdx, rdx
    syscall
    mov rbx, rax
    
    sub rsp, 8192
    mov word ptr [rsp], 2
    mov word ptr [rsp+2], 0x5000
    mov dword ptr [rsp+4], 0
    
    mov rax, 49
    mov rdi, rbx
    mov rsi, rsp
    mov rdx, 16
    syscall
    
    mov rax, 50
    mov rdi, rbx
    xor rsi, rsi
    syscall

main_loop:
    # Accept
    mov rax, 43
    mov rdi, rbx
    xor rsi, rsi
    xor rdx, rdx
    syscall
    mov r12, rax        # client fd
    
    # Read request
    mov rax, 0
    mov rdi, r12
    lea rsi, [rsp+16]
    mov rdx, 1024
    syscall
    cmp rax, 0
    jle close_only
    
    # Parse path
    lea rdi, [rsp+16+4]  # skip "GET "
    mov r14, rdi
parse_loop:
    cmp byte ptr [rdi], 0x20
    je end_parse
    cmp byte ptr [rdi], 0x0D
    je end_parse
    inc rdi
    jmp parse_loop
end_parse:
    mov byte ptr [rdi], 0
    
    # Open file
    mov rax, 2
    mov rdi, r14
    xor rsi, rsi
    xor rdx, rdx
    syscall
    cmp rax, 0
    jl close_only
    mov r15, rax
    
    # Read file
    mov rax, 0
    mov rdi, r15
    lea rsi, [rsp+2048]
    mov rdx, 4096
    syscall
    mov r13, rax
    
    # Close file
    mov rax, 3
    mov rdi, r15
    syscall
    
    # Send response
    mov rax, 1
    mov rdi, r12
    lea rsi, [headers]
    mov rdx, hdr_len
    syscall
    
    mov rax, 1
    mov rdi, r12
    lea rsi, [rsp+2048]
    mov rdx, r13
    syscall

close_only:
    # Close client and loop
    mov rax, 3
    mov rdi, r12
    syscall
    jmp main_loop
