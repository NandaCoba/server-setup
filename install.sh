#!/bin/bash
set -e

# Cek apakah nama domain sudah diisi saat menjalankan perintah
DOMAIN="$1"
if [ -z "$DOMAIN" ]; then
  read -p "Masukkan nama domain (contoh: nanda.com): " DOMAIN
fi

if [ -z "$DOMAIN" ]; then
  echo "❌ Nama domain tidak boleh kosong!"
  exit 1
fi

echo "🚀 Memulai setup server untuk domain: $DOMAIN ..."

# 1. Install Nginx & UFW
apt update -y
apt install -y nginx ufw

# 2. Konfigurasi Firewall
ufw allow 'Nginx Full'
ufw allow OpenSSH
ufw --force enable

# 3. Buat Halaman Web Dummy
mkdir -p "/var/www/$DOMAIN"
cat <<EOF > "/var/www/$DOMAIN/index.html"
<!DOCTYPE html>
<html>
<head>
  <title>Welcome to $DOMAIN</title>
  <style>
    body { font-family: sans-serif; text-align: center; margin-top: 15%; background: #f4f4f9; color: #333; }
    h1 { color: #0070f3; }
  </style>
</head>
<body>
  <h1>Server Berhasil Setup!</h1>
  <p>Website dummy untuk <b>$DOMAIN</b> sudah aktif dan berjalan di Nginx.</p>
</body>
</html>
EOF

# 4. Konfigurasi Virtual Host Nginx
cat <<EOF > "/etc/nginx/conf.d/$DOMAIN.conf"
server {
    listen 80;
    server_name $DOMAIN www.$DOMAIN;
    root /var/www/$DOMAIN;
    index index.html;

    location / {
        try_files \$uri \$uri/ =404;
    }
}
EOF

# 5. Bersihkan default & Restart Nginx
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl restart nginx

IP=$(hostname -I | awk '{print $1}')
echo "✅ SELESAI! Akses http://$DOMAIN (IP Server: $IP)"