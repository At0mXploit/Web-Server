#include <sys/socket.h>  // for socket(), AF_INET, SOCK_STREAM
#include <unistd.h>      // for close()
#include <stdlib.h>      // for exit()

int main() {
    // int socket(int domain, int type, int protocol);
    // socket(AF_INET, SOCK_STREAM, 0);
    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    
    // int close(int fd);
    // close(sockfd);
    close(sockfd);
    
    // void exit(int status);
    // exit(0);
    exit(0);
    
    // This line is never reached
    return 0;
}
