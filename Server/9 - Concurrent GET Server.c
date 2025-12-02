#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <stdlib.h>
#include <fcntl.h>
#include <string.h>
#include <sys/wait.h>

void handle_client(int client_fd) {
    // Read HTTP request
    char buffer[4096];
    int bytes_read = read(client_fd, buffer, sizeof(buffer) - 1);
    if (bytes_read <= 0) {
        close(client_fd);
        exit(0);
    }
    buffer[bytes_read] = '\0';
    
    // Parse GET request
    char *path_start = strchr(buffer, ' ') + 1;  // Skip "GET "
    char *path_end = strchr(path_start, ' ');    // Find next space
    *path_end = '\0';  // Null-terminate the path
    
    // Open requested file
    int file_fd = open(path_start, O_RDONLY);
    if (file_fd < 0) {
        close(client_fd);
        exit(0);
    }
    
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
    exit(0);
}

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
    
    // Main server loop
    while (1) {
        // Accept connection
        int client_fd = accept(sockfd, NULL, NULL);
        
        // Fork to handle client
        pid_t pid = fork();
        
        if (pid == 0) {
            // Child process
            close(sockfd);  // Child doesn't need listening socket
            handle_client(client_fd);
        } else if (pid > 0) {
            // Parent process
            close(client_fd);  // Parent doesn't need client socket
            // Reap zombie processes
            waitpid(-1, NULL, WNOHANG);
        } else {
            // Fork failed
            close(client_fd);
        }
    }
    
    close(sockfd);
    return 0;
}
