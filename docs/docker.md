# Menjalankan Wali dengan Docker

Wali berjalan sebagai dua *container*:

- `web`: Next.js, hanya terbuka di `127.0.0.1:3000` pada mesin itu.
- `api`: FastAPI, hanya dapat dipanggil oleh `web`.

Data simulasi dan log audit ada di *volume* `wali_wali-state`, bukan di *image*.
File `.env` juga tidak pernah masuk ke *image*.

> **Batas saat ini:** Web belum punya login dan hanya menerima host lokal. Permintaan API lewat
> domain publik ditolak dengan kode 403. Jangan longgarkan aturan host sebelum login selesai.

## Cara A: build di VPS (disarankan)

VPS memerlukan Docker Engine dan plugin Compose.

```bash
git clone https://github.com/fadhilhusein/wali-agent.git
cd wali-agent
cp .env.example .env
docker compose build
docker compose run --rm --no-deps -T api python scripts/gen_guard_key.py >> .env
chmod 600 .env
nano .env                 # isi penyedia model, nama model, dan kunci API
docker compose up -d
docker compose ps         # tunggu sampai api berstatus "healthy"
```

Buat kunci *guard* satu kali saja. Kunci baru membatalkan mandat yang sudah ditandatangani.

## Cara B: pindahkan image dari komputer

Komputer dan VPS harus memakai arsitektur yang sama, misalnya x64. Jalankan di komputer:

```bash
docker compose build      # memerlukan file .env, boleh salinan dari .env.example
docker save -o wali-images.tar wali-api:latest wali-web:latest
scp wali-images.tar compose.yaml .env.example USER@IP_VPS:~/wali/
```

Folder `~/wali` harus sudah ada di VPS. Lalu jalankan di VPS:

```bash
cd ~/wali
docker load -i wali-images.tar
cp .env.example .env
docker compose run --rm --no-deps -T api python scripts/gen_guard_key.py >> .env
chmod 600 .env
nano .env
docker compose up -d --no-build
```

## Periksa hasil

```bash
curl http://127.0.0.1:3000/api/wali/info
```

Untuk membuka web VPS dari komputer kamu, sebelum domain publik siap:

```bash
ssh -L 3000:127.0.0.1:3000 USER@IP_VPS
```

Lalu buka http://localhost:3000 di *browser*.

## Perintah harian

| Tujuan | Perintah |
| --- | --- |
| Lihat log | `docker compose logs -f` |
| Perbarui setelah `git pull` | `docker compose up -d --build` |
| Hentikan, data tetap ada | `docker compose down` |
| Hapus semua data simulasi | `docker compose down -v` |

Jalankan hanya satu `api`. Batas mingguan dan antrean konfirmasi tersimpan di memori proses.
