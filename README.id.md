# SSD Build Guard untuk Antigravity

[English](README.md) | **Bahasa Indonesia**

Rule global yang membuat agent Antigravity **bertanya dulu** sebelum build atau install di atas 500 MB, lalu menawarkan agar cache dan artefaknya diarahkan ke HDD. Tujuannya menghemat umur tulis (TBW) dan ruang SSD.

> Catatan: Ini bukan "brain", melainkan **plugin lokal berisi rule** di `%USERPROFILE%\.gemini\config\plugins\ssd-build-guard\`.

## Cara pasang (pilih salah satu)

### A. Installer otomatis (PowerShell)
1. Download [`install.ps1`](install.ps1).
2. Buka PowerShell di folder tersebut, lalu jalankan:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\install.ps1
   ```
3. Masukkan huruf drive HDD (misal `D`). Pilihan untuk memindahkan cache global cargo/npm/pip/uv/gradle bersifat opsional.
4. Restart Antigravity, lalu pastikan **SSD Build Guard** aktif di **Customizations / Plugins**.

Opsi lanjutan:
```powershell
.\install.ps1 -HddDrive D -ThresholdMB 1000 -MinFreeGB 30
```

### B. Pasang lewat agent (tanpa jalankan skrip)
1. Download [`INSTALL-WITH-AGENT.id.md`](INSTALL-WITH-AGENT.id.md).
2. Di chat Antigravity, ketik:
   > *"Baca file `INSTALL-WITH-AGENT.id.md` ini dan pasang SSD Build Guard sesuai instruksinya."*
3. Jawab pertanyaan agent soal drive HDD, lalu restart Antigravity.

## Cara menguji
Tanya agent: *"jelaskan SSD guard yang aktif di host ini"*, atau minta dia `npm install` / `cargo build` di proyek besar. Agent seharusnya berhenti dan menawarkan **Opsi A (HDD)** atau **Opsi B (SSD)**.

## Uninstall
```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```
Cache di HDD dan env var tidak ikut dihapus.

## Kustomisasi
Edit `%USERPROFILE%\.gemini\config\plugins\ssd-build-guard\rules\AGENTS.md` untuk mengubah ambang batas atau menambah proyek di bagian **Pre-Approved SSD Projects** (proyek yang boleh build di SSD tanpa ditanya).
