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

server_loop:
    # Accept
    mov rax, 43
    mov rdi, rbx
    xor rsi, rsi
    xor rdx, rdx
    syscall
    mov r12, rax
    
    # Fork
    mov rax, 57         # fork
    syscall
    
    cmp rax, 0
    jz child
    # Parent
    
    # Close client socket in parent
    mov rax, 3
    mov rdi, r12
    syscall
    
    jmp server_loop

child:
    # Child: close listening socket
    mov rax, 3
    mov rdi, rbx
    syscall
    
    # Handle request
    mov rax, 0          # read request
    mov rdi, r12
    lea rsi, [rsp+16]
    mov rdx, 1024
    syscall
    cmp rax, 0
    jle child_done
    
    # Parse path
    lea rdi, [rsp+16+4]
    mov r14, rdi
parse:
    cmp byte ptr [rdi], 0x20
    je endp
    cmp byte ptr [rdi], 0x0D
    je endp
    inc rdi
    jmp parse
endp:
    mov byte ptr [rdi], 0
    
    # Open file
    mov rax, 2
    mov rdi, r14
    xor rsi, rsi
    xor rdx, rdx
    syscall
    cmp rax, 0
    jl child_done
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

child_done:
    # Close client and exit
    mov rax, 3
    mov rdi, r12
    syscall
    
    mov rax, 60
    xor rdi, rdi
    syscall
