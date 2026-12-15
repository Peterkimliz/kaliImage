#!/bin/bash
set -e

# Generate SSH host keys at runtime
ssh-keygen -A

# Install the public key from the env var
mkdir -p /home/kali/.ssh
echo "$SSH_PUBLIC_KEY" > /home/kali/.ssh/authorized_keys
chown -R kali:kali /home/kali/.ssh
chmod 700 /home/kali/.ssh
chmod 600 /home/kali/.ssh/authorized_keys

# Dummy listener so Koyeb's health check on port 8000 passes
python3 -m http.server 8000 --directory /tmp >/dev/null 2>&1 &

exec /usr/sbin/sshd -D -e
