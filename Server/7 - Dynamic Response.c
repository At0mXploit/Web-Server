#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <stdlib.h>
#include <fcntl.h>
#include <string.h>
#include <stdio.h>

int main() {
    // Create socket
    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    
    // Bind to port 80
    struct sockaddr_in addr;
    addr.sin_family = AF_INET;
    addr.sin_port = htons(80);
    addr.sin_addr.s_addr = INADDR_ANY;
    bind(sockfd, (struct sockaddr*)&addr, sizeof(addr));
    
    // Listen for connections
    listen(sockfd, 0);
    
    // Accept connection
    int client_fd = accept(sockfd, NULL, NULL);
    
    // Read HTTP request
    char buffer[4096];
    int bytes_read = read(client_fd, buffer, sizeof(buffer) - 1);
    buffer[bytes_read] = '\0';
    
    // Parse GET request to get filename
    // Format: "GET /filename HTTP/1.1\r\n..."
    char *path_start = strchr(buffer, ' ') + 1;  // Skip "GET "
    char *path_end = strchr(path_start, ' ');    // Find next space
    *path_end = '\0';  // Null-terminate the path
    
    // Skip leading '/' if present
    if (*path_start == '/') {
        path_start++;
    }
    
    // Open requested file
    int file_fd = open(path_start, O_RDONLY);
    
    // Send HTTP headers
    char *headers = "HTTP/1.0 200 OK\r\n\r\n";
    write(client_fd, headers, strlen(headers));
    
    // Read file and send to client
    char file_buffer[4096];
    int file_bytes;
    while ((file_bytes = read(file_fd, file_buffer, sizeof(file_buffer))) > 0) {
        write(client_fd, file_buffer, file_bytes);
    }
    
    // Cleanup
    close(file_fd);
    close(client_fd);
    close(sockfd);
    
    exit(0);
}
