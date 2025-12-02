#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <stdlib.h>
#include <string.h>

int main() {
    // Create socket
    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    
    // Set up address structure
    struct sockaddr_in addr;
    addr.sin_family = AF_INET;
    addr.sin_port = htons(80);
    addr.sin_addr.s_addr = INADDR_ANY;
    
    // Bind socket to address
    bind(sockfd, (struct sockaddr*)&addr, sizeof(addr));
    
    // Listen for incoming connections
    listen(sockfd, 0);
    
    // Accept a connection
    int client_fd = accept(sockfd, NULL, NULL);
    
    // Send HTTP response
    char *response = "HTTP/1.0 200 OK\r\n\r\n";
    write(client_fd, response, strlen(response));
    
    // Close sockets
    close(client_fd);
    close(sockfd);
    
    // Exit
    exit(0);
}
