#!/bin/bash
set -e

# 1. Cek argumen domain atau minta input dari terminal (/dev/tty)
DOMAIN="$1"
if [ -z "$DOMAIN" ] && [ -e /dev/tty ]; then
  read -p "Masukkan nama domain (contoh: nanda.com): " DOMAIN < /dev/tty
fi

if [ -z "$DOMAIN" ]; then
  echo "❌ Nama domain tidak boleh kosong!"
  echo "   Contoh: curl -sL https://raw.githubusercontent.com/NandaCoba/server-setup/main/install.sh | sudo bash -s nanda.com"
  exit 1
fi

echo "🚀 Memulai setup server untuk domain: $DOMAIN ..."

# 2. Install Nginx & UFW
apt update -y
apt install -y nginx ufw

# 3. Konfigurasi Firewall
ufw allow 'Nginx Full'
ufw allow OpenSSH
ufw --force enable

# 4. Buat Halaman Web Dummy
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
  <h1>Ananda Lukman Ramadhan</h1>
  <h1>04TPLE001</h1>
  <h1>Hobby Ngoding</h1>
  <h1>alasan masuk TI karena suka ngoding</h1>
  <p>Website dummy untuk <b>$DOMAIN</b> sudah aktif dan berjalan di Nginx.</p>
</body>
</html>
EOF

# 5. Hapus seluruh konfigurasi default Nginx sebelum membuat vhost baru
rm -f /etc/nginx/sites-enabled/default /etc/nginx/conf.d/default.conf

# 6. Konfigurasi Virtual Host Nginx (jadikan default_server)
cat <<EOF > "/etc/nginx/conf.d/$DOMAIN.conf"
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name $DOMAIN www.$DOMAIN _;
    root /var/www/$DOMAIN;
    index index.html;

    location / {
        try_files \$uri \$uri/ =404;
    }
}
EOF

# 7. Validasi & Restart Nginx
nginx -t
systemctl restart nginx

IP=$(hostname -I | awk '{print $1}')
echo "✅ SELESAI! Akses http://$DOMAIN atau http://$IP"
