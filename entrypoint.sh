#!/bin/bash
set -e

# SSH host keys and authorized key
ssh-keygen -A
mkdir -p /home/kali/.ssh
echo "$SSH_PUBLIC_KEY" > /home/kali/.ssh/authorized_keys
chown -R kali:kali /home/kali/.ssh
chmod 700 /home/kali/.ssh
chmod 600 /home/kali/.ssh/authorized_keys

# Health-check listener for Koyeb (serves only "ok")
mkdir -p /srv/health
echo "ok" > /srv/health/index.html
python3 -m http.server 8000 --directory /srv/health >/dev/null 2>&1 &

# Tailscale in userspace mode (no TUN device or privileges needed)
mkdir -p /var/lib/tailscale
tailscaled --tun=userspace-networking \
  --state=/var/lib/tailscale/tailscaled.state >/var/log/tailscaled.log 2>&1 &
sleep 3
tailscale up --authkey="$TS_AUTHKEY" --hostname=kali-koyeb \
  || echo "tailscale up failed, check TS_AUTHKEY"

exec /usr/sbin/sshd -D -e
