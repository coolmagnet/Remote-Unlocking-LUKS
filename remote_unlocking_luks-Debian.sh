#!/bin/bash

# Client PC to unlock: ssh -i unlock_dropbear -p 2222 root@10.0.0.101
# Add 'net.ifnames=0' parameter to /etc/default/grub to disable predictable network interface names (e.g., eth0 instead of enx...).

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "Error: This script must be run as root." >&2
    exit 1
fi

# Initial install of 'dropbear-initramfs' will show WARNING message, safe to ignore.
# dropbear: WARNING: Invalid authorized_keys file, SSH login to initramfs won't work!
apt update && apt -y install dropbear dropbear-initramfs busybox cryptsetup


SSH_KEY='/dev/shm/unlock_dropbear'

ssh-keygen -t rsa -b 4096 -f $SSH_KEY
sh -c "cat ${SSH_KEY}.pub > /etc/dropbear/initramfs/authorized_keys"
chmod 600 /etc/dropbear/initramfs/authorized_keys
chown root:root /etc/dropbear/initramfs/authorized_keys

# Static IP (Make sure to call the correct network interface)
echo 'IP=10.0.0.99::10.0.0.1:255.255.255.0:debianhost:eth0:none' >> /etc/initramfs-tools/initramfs.conf
# DHCP
#echo 'IP=dhcp' >> /etc/initramfs-tools/initramfs.conf

echo 'DROPBEAR_OPTIONS="-I 600 -j -k -p 2222 -s"' > /etc/dropbear/initramfs/dropbear.conf


update-initramfs -u -k all
update-grub

echo -e "\nCopy $SSH_KEY to client PC for remote unlocking\n"

exit 0

