FROM kalilinux/kali-rolling

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      openssh-server sudo ca-certificates curl gnupg git nmap python3 netcat-openbsd && \
    rm -rf /var/lib/apt/lists/* && \
    mkdir -p /run/sshd && \
    useradd -m -s /bin/bash kali && \
    usermod -aG sudo kali && \
    echo "kali ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/kali && \
    chmod 440 /etc/sudoers.d/kali && \
    sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config && \
    sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config && \
    sed -i 's/^#\?PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config
    
RUN curl -fsSL https://pkgs.tailscale.com/stable/tailscale_1.106.6_amd64.tgz -o /tmp/ts.tgz && \
    tar -xzf /tmp/ts.tgz -C /tmp && \
    cp /tmp/tailscale_1.106.6_amd64/tailscale /tmp/tailscale_1.106.6_amd64/tailscaled /usr/local/bin/ && \
    rm -rf /tmp/ts.tgz /tmp/tailscale_1.106.6_amd64

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 22 8000
CMD ["/entrypoint.sh"]
