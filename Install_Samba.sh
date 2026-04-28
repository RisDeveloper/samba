#!/bin/bash

# Pastikan script dijalankan sebagai root
if [ "$EUID" -ne 0 ]; then 
  echo "Harap jalankan sebagai root (gunakan sudo)"
  exit
fi

# 1. Update dan Install Samba
echo "Menginstall Samba..."
apt update && apt install samba -y

# 2. Konfigurasi Folder
read -p "Masukkan nama folder share yang ingin dibuat (contoh: data_share): " FOLDER_NAME
SHARE_PATH="/home/$SUDO_USER/$FOLDER_NAME"

echo "Membuat folder di $SHARE_PATH..."
mkdir -p "$SHARE_PATH"

# Memberikan akses penuh ke folder
chmod 777 "$SHARE_PATH"
chown nobody:nogroup "$SHARE_PATH"

# 3. Backup konfigurasi asli
cp /etc/samba/smb.conf /etc/samba/smb.conf.bak

# 4. Menambahkan konfigurasi ke smb.conf
echo "Menambahkan konfigurasi ke /etc/samba/smb.conf..."
cat <<EOF >> /etc/samba/smb.conf

[$FOLDER_NAME]
   path = $SHARE_PATH
   browseable = yes
   read only = no
   guest ok = yes
   force user = $SUDO_USER
EOF

# 5. Membuat Password Samba
echo "--- Pengaturan User Samba ---"
echo "Masukkan password untuk user: $SUDO_USER"
smbpasswd -a "$SUDO_USER"

# 6. Restart Service
echo "Restarting Samba Service..."
systemctl restart smbd

echo "------------------------------------------------"
echo "Selesai! Folder '$FOLDER_NAME' telah dibagikan."
echo "Alamat akses di Windows: \\\\$(hostname -I | awk '{print $1}')\\$FOLDER_NAME"
echo "------------------------------------------------"