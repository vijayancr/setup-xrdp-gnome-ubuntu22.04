#!/bin/bash

# XRDP + GNOME Desktop Setup Script
# Author: Vijayarangan
# Description: Fully automated XRDP + GNOME setup on Ubuntu

set -e

# Ask for username and password
read -p "Enter the username to create: " NEWUSER
read -s -p "Enter the password for $NEWUSER: " USERPASS
echo
read -s -p "Confirm password: " USERPASS_CONFIRM
echo

if [ "$USERPASS" != "$USERPASS_CONFIRM" ]; then
    echo "❌ Passwords do not match. Exiting."
    exit 1
fi

echo "✅ Starting XRDP + GNOME setup..."

# Update system
apt update && apt upgrade -y

# Install GNOME and XRDP
apt install -y ubuntu-desktop xrdp dbus-x11 x11-apps

# Enable XRDP
systemctl enable xrdp
systemctl start xrdp

# Add user if not exists
if id "$NEWUSER" &>/dev/null; then
    echo "ℹ️ User $NEWUSER already exists."
else
    adduser --disabled-password --gecos "" "$NEWUSER"
    echo "$NEWUSER:$USERPASS" | chpasswd
    usermod -aG sudo "$NEWUSER"
    echo "✅ User $NEWUSER created and added to sudo group."
fi

# Configure GNOME for XRDP
echo "gnome-session" > /home/$NEWUSER/.xsession
chown $NEWUSER:$NEWUSER /home/$NEWUSER/.xsession

# Fix Polkit issue
cat <<EOF >/etc/polkit-1/localauthority/50-local.d/45-allow-colord.pkla
[Allow Colord all Users]
Identity=unix-user:*
Action=org.freedesktop.color-manager.*
ResultAny=yes
ResultInactive=yes
ResultActive=yes
EOF

# Restart XRDP
systemctl restart xrdp

echo "✅ XRDP + GNOME setup complete!"
echo "👉 You can now connect using RDP client with:"
echo "   Server IP: $(hostname -I | awk '{print $1}')"
echo "   Username : $NEWUSER"
echo "   Password : (the one you set above)"
