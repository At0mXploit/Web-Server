#include <sys/socket.h>  // for socket(), bind(), AF_INET, SOCK_STREAM
#include <netinet/in.h>  // for struct sockaddr_in, INADDR_ANY
#include <arpa/inet.h>   // for htons()
#include <unistd.h>      // for close()
#include <stdlib.h>      // for exit()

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
    
    // Close socket
    close(sockfd);
    
    // Exit
    exit(0);
    
    return 0;
}
