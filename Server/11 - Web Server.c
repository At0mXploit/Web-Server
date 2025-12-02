#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <fcntl.h>

#define BUFFER_SIZE 1024
#define PORT 0x5000  // 20480 in decimal (0x5000 = 80 << 8 | 0)

// Function prototypes
size_t get_len(const char *str);
void write_to_buf(const char *start, const char *end, char *buffer);
char *get_nth_substr(const char *str, int n, const char *substr);

int main() {
    int sockfd, connfd;
    pid_t pid;
    struct sockaddr_in server_addr;
    
    // 1. Create socket
    sockfd = socket(AF_INET, SOCK_STREAM, 0);
    if (sockfd < 0) {
        perror("Socket creation failed");
        exit(EXIT_FAILURE);
    }
    
    // 2. Bind socket to address
    memset(&server_addr, 0, sizeof(server_addr));
    server_addr.sin_family = AF_INET;
    server_addr.sin_addr.s_addr = INADDR_ANY;
    server_addr.sin_port = htons(PORT);
    
    if (bind(sockfd, (struct sockaddr *)&server_addr, sizeof(server_addr)) < 0) {
        perror("Bind failed");
        exit(EXIT_FAILURE);
    }
    
    // 3. Listen on socket
    if (listen(sockfd, 0) < 0) {
        perror("Listen failed");
        exit(EXIT_FAILURE);
    }
    
    // Main accept loop
    while (1) {
        // 4. Accept a connection
        connfd = accept(sockfd, NULL, NULL);
        if (connfd < 0) {
            perror("Accept failed");
            continue;
        }
        
        // 5. Fork process
        pid = fork();
        if (pid < 0) {
            perror("Fork failed");
            close(connfd);
            continue;
        }
        
        if (pid > 0) {
            // Parent process - close connection and continue listening
            close(connfd);
            continue;
        } else {
            // Child process - serve the connection
            // Close listening socket in child
            close(sockfd);
            
            // Read from connection
            char read_buffer[BUFFER_SIZE];
            ssize_t bytes_read = read(connfd, read_buffer, sizeof(read_buffer) - 1);
            if (bytes_read > 0) {
                read_buffer[bytes_read] = '\0';
                
                // Parse the HTTP request
                char file_name_buffer[BUFFER_SIZE];
                
                // Find first space (between method and path)
                char *path_start = get_nth_substr(read_buffer, 1, " ");
                if (path_start == NULL) {
                    close(connfd);
                    exit(EXIT_FAILURE);
                }
                
                // Find second space (between path and protocol)
                char *path_end = get_nth_substr(read_buffer, 2, " ");
                if (path_end == NULL) {
                    close(connfd);
                    exit(EXIT_FAILURE);
                }
                
                // Extract filename from path
                write_to_buf(path_start, path_end - 1, file_name_buffer);
                
                // Check request type (GET or POST)
                if (read_buffer[0] == 'G') {  // GET request
                    // Open the requested file
                    int file_fd = open(file_name_buffer, O_RDONLY);
                    if (file_fd >= 0) {
                        // Read file contents
                        char file_content[BUFFER_SIZE];
                        ssize_t file_bytes = read(file_fd, file_content, sizeof(file_content) - 1);
                        
                        if (file_bytes > 0) {
                            file_content[file_bytes] = '\0';
                            
                            // Send HTTP response header
                            const char *response_header = "HTTP/1.0 200 OK\r\n\r\n";
                            write(connfd, response_header, strlen(response_header));
                            
                            // Send file content
                            write(connfd, file_content, file_bytes);
                        }
                        
                        close(file_fd);
                    } else {
                        // File not found - send error response
                        const char *not_found = "HTTP/1.0 404 Not Found\r\n\r\n";
                        write(connfd, not_found, strlen(not_found));
                    }
                } else {  // POST request
                    // Open file for writing (create if doesn't exist)
                    int file_fd = open(file_name_buffer, O_WRONLY | O_CREAT, 0777);
                    if (file_fd >= 0) {
                        // Find the double CRLF that separates headers from body
                        char *body_start = get_nth_substr(read_buffer, 1, "\r\n\r\n");
                        if (body_start != NULL) {
                            // Move past the delimiter
                            body_start += 4;  // Skip "\r\n\r\n"
                            
                            // Calculate body length
                            size_t body_len = get_len(body_start) - 1;
                            
                            // Write body to file
                            write(file_fd, body_start, body_len);
                        }
                        
                        close(file_fd);
                        
                        // Send success response
                        const char *response_header = "HTTP/1.0 200 OK\r\n\r\n";
                        write(connfd, response_header, strlen(response_header));
                    }
                }
            }
            
            // Close connection and exit child process
            close(connfd);
            exit(EXIT_SUCCESS);
        }
    }
    
    // Cleanup (unreachable in this code)
    close(sockfd);
    return 0;
}

// Get length of null-terminated string (including null terminator)
size_t get_len(const char *str) {
    size_t len = 0;
    while (str[len] != '\0') {
        len++;
    }
    return len + 1;  // Include null terminator
}

// Copy bytes from start to end (exclusive) to buffer
void write_to_buf(const char *start, const char *end, char *buffer) {
    // Move start pointer to first character after the delimiter
    start++;
    
    while (start <= end) {
        *buffer = *start;
        buffer++;
        start++;
    }
    
    *buffer = '\0';  // Null-terminate the buffer
}

// Find the last character of the nth occurrence of substring
char *get_nth_substr(const char *str, int n, const char *substr) {
    int occurrences = 0;
    const char *substr_ptr = substr;
    
    while (*str != '\0') {
        if (*str == *substr_ptr) {
            substr_ptr++;
            if (*substr_ptr == '\0') {
                // Found complete substring
                occurrences++;
                substr_ptr = substr;
                
                if (occurrences == n) {
                    return (char *)str;  // Return pointer to last character of match
                }
            }
        } else {
            substr_ptr = substr;  // Reset substring pointer on mismatch
        }
        str++;
    }
    
    return NULL;  // Not enough occurrences
}
