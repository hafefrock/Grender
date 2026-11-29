# Render video

Grender menggunakan fitur **Movie Maker** bawaan Godot. Fitur ini menjalankan simulasi dengan frame rate tetap agar gerakan tidak bergantung pada kecepatan komputer.

## Render video

Dari terminal pada komputer yang sudah memasang Godot:

```bash
godot --path . --write-movie renders/grender-preview.avi --fixed-fps 30 --resolution 1280x720
```

Buat folder `renders` terlebih dahulu. Untuk kualitas final, ubah resolusi ke `1920x1080`.

Godot juga mendukung output OGV dan rangkaian PNG. Format dan opsi yang tersedia dapat berbeda menurut versi/build Godot yang digunakan.

## Render dari editor

1. Buka proyek di Godot.
2. Aktifkan tombol **Movie Maker** (ikon rol film).
3. Atur lokasi output pada Project Settings → Editor → Movie Writer.
4. Jalankan scene utama.

## Audio

Movie Maker Godot dapat merekam audio yang diproses oleh engine. Untuk narasi, musik, dan efek suara, audio perlu dimasukkan ke scene dan diatur waktunya. Tahap integrasi narasi eksternal dan finalisasi MP4 akan ditambahkan setelah pipeline dasar teruji.

## Batasan versi awal

- Belum ada editor timeline khusus.
- Belum ada impor rig/karakter eksternal.
- Belum ada sinkronisasi narasi otomatis.
- Belum ada konversi MP4 otomatis.
- Render perlu diuji pada perangkat/versi Godot target sebelum dianggap siap produksi.
