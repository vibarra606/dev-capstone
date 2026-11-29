# all this does is start from a base Ubuntu Linux image, very similar to the buisiness-box one but just a different OS
FROM ubuntu:22.04  

# this is all one command, it updates the package list, installs bind9 and some related utilities, and then cleans up the apt cache to reduce the image size
RUN apt-get update && apt-get install -y \ 
    bind9 \
    bind9utils \
    bind9-doc \
    dnsutils \
    && rm -rf /var/lib/apt/lists/*

# this just takes the file on the computer (in the dns-environment directory) and copies it into the container at the specified location where BIND9 expects to find its configuration files. The first line copies the main configuration file, and the second line copies the zone files.
COPY named.conf.local /etc/bind/named.conf.local
COPY zones /etc/bind/zones

# this tells Docker to expose port 53 for both UDP and TCP traffic, which is the standard port for DNS queries. This allows other containers or services to communicate with the DNS server running in this container.
EXPOSE 53/udp 53/tcp

# this is the command that will be run when the container starts. It starts the BIND9 DNS server in the foreground (the -g option) and specifies the main configuration file to use (the -c option). Running it in the foreground is important for Docker containers, as it allows Docker to manage the process and keep the container running. 
CMD ["named", "-g", "-c", "/etc/bind/named.conf"]

#this is all what basically build out tiny DNS server that can be used in a containerized environment. It uses BIND9, a popular DNS server software, and is configured to serve DNS queries based on the provided configuration and zone files. The Dockerfile sets up the necessary environment, installs the required software, and ensures that the DNS server is ready to run when the container starts.
# it will actually answer DNS queries for our SPF and DMARC TXT records, just like a real DNS server would. This is useful for testing and development purposes, especially when working with email authentication mechanisms like SPF and DMARC, which rely on DNS records to function correctly.