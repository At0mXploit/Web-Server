#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <stdlib.h>

int main() {
    // Create socket
    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    
    // Set up address structure
    struct sockaddr_in addr;
    addr.sin_family = AF_INET;
    addr.sin_port = htons(80);           // Port 80
    addr.sin_addr.s_addr = INADDR_ANY;   // 0.0.0.0
    
    // Bind socket to address
    bind(sockfd, (struct sockaddr*)&addr, sizeof(addr));
    
    // Listen for incoming connections
    listen(sockfd, 0);
    
    // Accept a connection
    struct sockaddr_in client_addr;
    socklen_t client_len = sizeof(client_addr);
    int client_fd = accept(sockfd, (struct sockaddr*)&client_addr, &client_len);
    
    // Close client socket
    close(client_fd);
    
    // Close listening socket
    close(sockfd);
    
    // Exit
    exit(0);
}
