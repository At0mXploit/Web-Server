.intel_syntax noprefix
.global _start

.section .rodata
response: .ascii "HTTP/1.0 200 OK\r\n\r\n"
resp_len = . - response

.section .text
_start:
    # Setup server
    mov rax, 41
    mov rdi, 2
    mov rsi, 1
    xor rdx, rdx
    syscall
    mov rbx, rax        # listening socket = 3
    
    sub rsp, 65536      # Allocate buffer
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
    # Accept connection
    mov rax, 43
    mov rdi, rbx
    xor rsi, rsi
    xor rdx, rdx
    syscall
    mov r12, rax        # client_fd = 4
    
    # Fork
    mov rax, 57
    syscall
    test rax, rax
    jnz parent

child:
    # Child: close listening socket (3)
    mov rax, 3
    mov rdi, rbx
    syscall
    
    # Read request
    mov rax, 0
    mov rdi, r12        # client_fd = 4
    lea rsi, [rsp+16]   # buffer
    mov rdx, 65500
    syscall
    mov r13, rax        # bytes_read
    
    # Check if POST
    lea rdi, [rsp+16]
    cmp dword ptr [rdi], 0x54534f50  # "POST"
    jne exit_child
    
    # Get filename (skip "POST ")
    lea rdi, [rsp+16+5]
    mov r14, rdi        # r14 = "/tmp/tmp..."
    
find_filename_end:
    cmp byte ptr [rdi], 0x20    # space
    je found_filename_end
    inc rdi
    jmp find_filename_end
    
found_filename_end:
    mov byte ptr [rdi], 0       # null-terminate filename
    
    # Find body (search for \r\n\r\n)
    lea rdi, [rsp+16]           # start of buffer
    lea r15, [rsp+16]           # also start
    add r15, r13                # r15 = end of buffer
    
search_crlf:
    cmp rdi, r15
    jge no_body_found
    
    # Check for \r\n\r\n (0x0D0A0D0A in memory = 0x0A0D0A0D in little-endian)
    cmp dword ptr [rdi], 0x0a0d0a0d
    je found_body_start
    
    inc rdi
    jmp search_crlf

found_body_start:
    add rdi, 4                  # skip \r\n\r\n
    mov rsi, rdi                # rsi = body start
    mov rdx, r15                # rdx = buffer end
    sub rdx, rsi                # rdx = body length
    jmp open_file

no_body_found:
    # No body found
    xor rdx, rdx                # body length = 0
    lea rsi, [rsp+16]           # dummy pointer
    add rsi, r13

open_file:
    # Save body pointer and length (rsi and rdx will be overwritten by open)
    push rsi                    # save body pointer
    push rdx                    # save body length
    
    # Open file: O_WRONLY|O_CREAT = 65, permissions = 0777
    mov rax, 2                  # open
    mov rdi, r14                # filename
    mov rsi, 65                 # O_WRONLY|O_CREAT
    mov rdx, 0777               # permissions
    syscall
    
    cmp rax, 0
    jl cleanup_and_exit
    mov r15, rax                # file_fd = 3
    
    # Write body to file
    pop rdx                     # restore body length
    pop rsi                     # restore body pointer
    mov rax, 1                  # write
    mov rdi, r15                # file_fd
    syscall
    
    # Close file
    mov rax, 3
    mov rdi, r15
    syscall
    
    # Send response
    mov rax, 1
    mov rdi, r12                # client_fd
    lea rsi, [response]
    mov rdx, resp_len
    syscall
    
    jmp exit_child

cleanup_and_exit:
    # Clean up stack if we pushed but didn't pop
    add rsp, 16                 # remove 2 pushed values if open failed

exit_child:
    # Close client and exit
    mov rax, 3
    mov rdi, r12
    syscall
    
    mov rax, 60
    xor rdi, rdi
    syscall

parent:
    # Parent: close client and loop
    mov rax, 3
    mov rdi, r12
    syscall
    jmp server_loop
