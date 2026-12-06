SysGuard: Pengelolaan dan Integritas Arsip Log (Proyek B)

1. Tujuan

SysGuard merupakan proyek pengelolaan dan integritas arsip log yang bertujuan mengumpulkan dan memilah log simulasi berdasarkan severity, mengarsipkannya, serta mendeteksi perubahan arsip menggunakan checksum SHA-256. Seluruh pipeline berjalan di dalam container Docker.

2. Kebutuhan Lingkungan

Windows 11 dengan WSL2 (Ubuntu).

Docker Desktop dengan WSL Integration aktif.

Git dan GitHub CLI (gh).

Proyek di-clone dan dijalankan dari folder home WSL.

3. Arsitektur Sistem

Host WSL                         Container sysguard-logtools
-----------------------          --------------------------------
Git, gh, monitor.sh       <--->  log-generator.sh
sshd (key-only, localhost)        log-collector.sh
scripts/ (read-only)      --->   /app/scripts
data/ (read-write)        --->   /data
                                 log-archiver.sh
                                 integrity-checker.sh
                                 run-pipeline.sh

Container menggunakan network bridge sysguard_sysguard-net tanpa port terbuka.

Pembagian Komponen:

Host: Git/GitHub, SSH/SCP, monitor.sh, dan Docker Compose.

Container: Seluruh skrip pipeline dengan user non-root, cap_drop: ALL, dan no-new-privileges.

Batas resource: 0.5 CPU dan 256 MiB.

Container tidak menggunakan privileged mode, Docker socket, maupun SSH server di dalam container.

4. Instalasi

Clone repository ke folder home WSL:

git clone https://github.com/bajry17/FinalProject_OS.git ~/FinalProject_OS
cd ~/FinalProject_OS

Salin konfigurasi environment dan sesuaikan UID/GID:

cp .env.example .env
sed -i "s/^HOST_UID=.*/HOST_UID=$(id -u)/; s/^HOST_GID=.*/HOST_GID=$(id -g)/" .env

Bangun dan jalankan container:

docker compose up -d --build

5. Menjalankan Sistem

Jalankan pipeline menggunakan perintah:

docker compose exec -T logtools bash /app/scripts/run-pipeline.sh

Hasil proses tersimpan di:

data/processed: log berdasarkan severity dan summary.txt.

data/archives: arsip .tar.gz, checksum .sha256, dan integrity.log.

6. Pengujian

Pengujian dilakukan melalui dua metode:

Pengujian skrip individual: Mengikuti panduan pengujian pada folder evidence dengan skenario M01–M07, S01–S08, dan D01–D08.

Pengujian integrasi: Menjalankan run-pipeline.sh untuk menguji keberhasilan pipeline dan menggunakan COLLECT_SRC=/folder/tidak/ada untuk menguji kondisi kegagalan.

7. Monitoring

Jalankan monitoring dari host WSL menggunakan:

bash scripts/monitor.sh

8. Cleanup

Hentikan container dan network menggunakan:

docker compose down

Catatan: Jangan menggunakan docker compose down -v agar data pada folder ./data tetap tersimpan.

9. Rollback

Untuk mengembalikan proyek ke versi P2-FINAL-v01, jalankan:

git checkout P2-FINAL-v01
docker compose up -d --build
