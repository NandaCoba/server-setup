# Auto Server Setup (Nginx + UFW)

Skrip otomatis satu baris untuk menginstal dan mengonfigurasi web server **Nginx**, firewall **UFW**, serta halaman web dummy berdasarkan nama domain yang dimasukkan pada server berbasis **Ubuntu / Debian**.

---

## Apa Saja yang Diinstal & Dikonfigurasi?

Skrip `install.sh` akan menjalankan tahapan berikut secara otomatis di server:

1. **Pembaruan Repositori (`apt update`)**
   * Memperbarui daftar paket terbaru dari repositori Ubuntu/Debian.
2. **Instalasi Paket Utama**
   * **`nginx`**: Web server untuk melayani permintaan HTTP/HTTPS dan menampilkan halaman web.
   * **`ufw` (Uncomplicated Firewall)**: Firewall bawaan untuk mengatur izin akses port jaringan server.
3. **Konfigurasi Keamanan Firewall (`UFW`)**
   * Membuka profil **`Nginx Full`** (mengizinkan lalu lintas masuk pada port `80` HTTP dan port `443` HTTPS).
   * Membuka akses **`OpenSSH`** (port `22`) agar koneksi remote SSH tidak terputus.
   * Mengaktifkan firewall secara otomatis (`ufw --force enable`).
4. **Pembuatan Direktori & Halaman Web Dummy**
   * Membuat folder root web di `/var/www/<nama-domain>`.
   * Membuat file `index.html` sederhana sebagai halaman uji coba bahwa server sudah aktif.
5. **Konfigurasi Virtual Host Nginx**
   * Menghapus konfigurasi bawaan (`sites-enabled/default` dan `conf.d/default.conf`) agar tidak bentrok.
   * Membuat blok server baru di `/etc/nginx/conf.d/<nama-domain>.conf` sebagai `default_server` untuk `<nama-domain>` dan `www.<nama-domain>`.
   * Memvalidasi sintaks (`nginx -t`) dan memuat ulang layanan Nginx (`systemctl restart nginx`).

---

## Cara Penggunaan

Jalankan salah satu perintah berikut di terminal server Ubuntu/Debian kamu:

### 1. Langsung dengan Nama Domain (Direkomendasikan)
Ganti `domainkamu.com` dengan nama domain yang diinginkan:

```bash
curl -sL [https://raw.githubusercontent.com/NandaCoba/server-setup/main/install.sh](https://raw.githubusercontent.com/NandaCoba/server-setup/main/install.sh) | sudo bash -s domainkamu.com
