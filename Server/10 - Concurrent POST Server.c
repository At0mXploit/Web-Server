#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <stdlib.h>
#include <fcntl.h>
#include <string.h>
#include <stdio.h>

void handle_client(int client_fd) {
    char buffer[65536];  // Larger buffer for POST data
    int total_read = read(client_fd, buffer, sizeof(buffer) - 1);
    
    if (total_read <= 0) {
        close(client_fd);
        exit(0);
    }
    buffer[total_read] = '\0';
    
    // Check if it's a POST request
    if (strncmp(buffer, "POST ", 5) != 0) {
        close(client_fd);
        exit(0);
    }
    
    // Parse filename from request line: "POST /filename HTTP/1.1"
    char *path_start = buffer + 5;  // Skip "POST "
    char *path_end = strchr(path_start, ' ');
    *path_end = '\0';
    
    // Find end of headers (double CRLF: \r\n\r\n)
    char *headers_end = strstr(buffer, "\r\n\r\n");
    if (!headers_end) {
        close(client_fd);
        exit(0);
    }
    
    // Calculate body length
    int headers_len = headers_end - buffer + 4;  // +4 for the \r\n\r\n
    int body_len = total_read - headers_len;
    
    // Open file for writing (create if doesn't exist, truncate if exists)
    int file_fd = open(path_start + 1, O_WRONLY | O_CREAT | O_TRUNC, 0644);
    if (file_fd < 0) {
        close(client_fd);
        exit(0);
    }
    
    // Write POST body to file
    write(file_fd, buffer + headers_len, body_len);
    close(file_fd);
    
    // Send 200 OK response
    char *response = "HTTP/1.0 200 OK\r\n\r\n";
    write(client_fd, response, strlen(response));
    
    close(client_fd);
    exit(0);
}

int main() {
    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    
    struct sockaddr_in addr;
    addr.sin_family = AF_INET;
    addr.sin_port = htons(80);
    addr.sin_addr.s_addr = INADDR_ANY;
    bind(sockfd, (struct sockaddr*)&addr, sizeof(addr));
    
    listen(sockfd, 0);
    
    while (1) {
        int client_fd = accept(sockfd, NULL, NULL);
        
        pid_t pid = fork();
        if (pid == 0) {
            close(sockfd);
            handle_client(client_fd);
        } else if (pid > 0) {
            close(client_fd);
            waitpid(-1, NULL, WNOHANG);
        } else {
            close(client_fd);
        }
    }
    
    close(sockfd);
    return 0;
}
