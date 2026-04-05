# TCExam Docker

Repo ini berisi setup Docker untuk menjalankan TCExam dengan Nginx, PHP-Apache, dan MariaDB.

## Cara pakai

1. Salin `.env.example` menjadi `.env`.
2. Isi minimal variabel berikut di `.env`:

```env
MYSQL_ROOT_PASSWORD=isi-password-db
TCEXAM_VERSION=16.3.7
PUBLISHED_HTTP_PORT=80
```

3. Jalankan container:

```bash
docker compose up --build -d
```

4. Buka di browser:

```text
http://localhost
```

Kalau `PUBLISHED_HTTP_PORT` diubah, sesuaikan port saat akses browser.

## Perintah singkat

```bash
docker compose logs -f
docker compose down
```
