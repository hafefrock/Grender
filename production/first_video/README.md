# Grender — Video Pertama (30 Detik)

Proyek mandiri untuk render film kartun 3D pertama Grender.

## Spesifikasi target
- Durasi: 30 detik
- Frame rate: 30 FPS (900 frame)
- Resolusi: 1920 × 1080 (16:9)
- Format akhir: MP4 / H.264
- Engine: Godot 4.4 Movie Maker

## Isi cerita
1. 0–5 detik: pembuka petualangan.
2. 5–13 detik: karakter menyapa dan melambaikan tangan.
3. 13–20 detik: karakter melompat penuh semangat.
4. 20–26 detik: balon melayang dan pesan tentang mimpi.
5. 26–30 detik: kartu penutup.

## Render otomatis
Workflow GitHub Actions akan berjalan saat file di folder ini berubah. Hasil MP4 diunggah sebagai artifact bernama `grender-first-30s-mp4` dan tersedia selama 30 hari pada halaman Actions.

Perintah render lokal (dengan Godot 4.4 dan FFmpeg):
```bash
godot --path production/first_video --write-movie production/first_video/renders/first.avi --fixed-fps 30 --resolution 1920x1080 --quit-after 900
ffmpeg -i production/first_video/renders/first.avi -c:v libx264 -crf 18 -pix_fmt yuv420p -movflags +faststart production/first_video/renders/first.mp4
```

Catatan: render belum dinyatakan berhasil sampai workflow menghasilkan artifact MP4 dan durasinya diperiksa.
