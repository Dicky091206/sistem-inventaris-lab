# LabInventory - Sistem Inventaris Laboratorium (Java Swing + JDBC + Java 2D)

## Langkah wajib sebelum dijalankan: siapkan database dan driver JDBC
Pengaturan bawaan di `db.properties` memakai **database MySQL/MariaDB bernama `lab`** (mis. XAMPP):
1. Jalankan MySQL, lalu impor **`sql/lab_inventory.sql`** (phpMyAdmin > Import, atau `mysql -u root -p < sql/lab_inventory.sql`).
   File ini membuat 4 tabel, mengisi data dari `barang.tsv`, `peminjam.tsv`, `transaksi.tsv`, dan membuat 5 view laporan.
2. Driver database **tidak dibundel**. Unduh `mysql-connector-j-8.4.0.jar` (mis.
   https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/8.4.0/mysql-connector-j-8.4.0.jar) dan salin ke folder **`lib/`**.
3. Sesuaikan `db.user` / `db.password` di `db.properties` bila perlu (XAMPP: `root`, kata sandi kosong).

Tanpa server MySQL, bisa memakai H2 tertanam: aktifkan baris H2 di `db.properties` dan taruh `h2-2.x.jar` di `lib/`
(data di `data/labdb.mv.db`, tabel dibuat otomatis). Bila database tidak bisa dibuka, aplikasi menampilkan pesan
kesalahan beserta daftar periksa lalu berhenti.

## Membuka di NetBeans
Butuh **JDK 17+**.
1. Ekstrak zip -> folder `LabInventory/`.
2. **File > Open Project...** pilih folder `LabInventory` -> **Open Project**.
   (NetBeans otomatis membuat `nbproject/build-impl.xml` dan `genfiles.properties`; itu normal.)
3. Pastikan JDK proyek 17+: klik kanan proyek > **Properties > Libraries > Java Platform** dan
   **Sources > Source/Binary Format = 17**.
4. Salin jar driver ke `lib/` (lihat atas), lalu **F6** (Run). Main class: `lab.Main`.
5. **Clean and Build** (Shift+F11) -> `dist/LabInventory.jar`; jalankan dari folder proyek dengan
   `java -jar dist/LabInventory.jar` (jar mencari `db.properties` dan `lib/` di folder kerja).

Bila NetBeans tidak mengenali proyek: **New Project > Java with Ant > Java Application with Existing Sources**,
Source Package Folder = `src`, Main Class = `lab.Main`.

## Database (JDBC) dan relasinya
Skema dibuat otomatis (`CREATE TABLE IF NOT EXISTS`) di `lab.db.Schema`; data contoh diisi saat database masih kosong.

| Tabel | Kolom penting | Relasi (FOREIGN KEY) |
|---|---|---|
| `lokasi` | id, nama, parent_id | `parent_id` -> `lokasi.id` (pohon, self-referencing) |
| `barang` | id, kode (unik), nama, kategori, satuan, stok, stok_min, lokasi_id | `lokasi_id` -> `lokasi.id` |
| `peminjam` | id, nim (unik), nama, instansi, telepon | - |
| `transaksi` | id, barang_id, peminjam_id, jumlah, tgl_pinjam, tgl_jatuh_tempo, tgl_kembali, catatan | `barang_id` -> `barang.id`, `peminjam_id` -> `peminjam.id` |

* Semua akses lewat `PreparedStatement` (tanpa penyambungan string ke SQL).
* **Transaksi database**: peminjaman (stok berkurang + catatan transaksi) dan pengembalian dijalankan dalam satu
  transaksi JDBC (`Database.jalankan` = commit / rollback), begitu juga pengisian data contoh.
* Data yang masih dirujuk tidak bisa dihapus (barang/peminjam ber-riwayat, lokasi yang punya sub-lokasi atau barang).

## Rekursi
Pohon lokasi (Gedung > Lab > Lemari > Rak) - `lab.service.LokasiTree`:
`totalUnit()`, `totalJenis()`, `jumlahTurunan()`, `tinggi()` (turun ke anak), `kedalaman()`, `jalur()`, `leluhurDari()`
(naik ke induk), `cari()`, `kumpulkan()` (DFS). Dipakai untuk: pencegahan siklus saat memindahkan lokasi, pohon `JTree`
(dibangun & dicari rekursif), laporan "Stok per Lokasi", daftar pilihan lokasi bersarang, dan tata letak treemap
(`TreemapLayout`: rekursi menurun pohon + rekursi pembagian biner).

## Java 2D (`lab.viz`)
* `BarChartPanel` - batang berkelompok (GradientPaint, garis putus-putus, label miring dengan AffineTransform).
* `DonutChartPanel` - cincin dari `Arc2D` + `Area`, irisan bergeser saat di-hover, hit-test sudut.
* `TreemapPanel` - peta stok per lokasi bersarang; klik ganda untuk masuk ke sub-lokasi.
* `StokBarRenderer` - bar stok di dalam sel tabel barang.
* Semua grafik dapat diekspor ke PNG (`ChartPanel.render` + `ChartExport`).

## Kelas
model: `Barang`, `Peminjam`, `Transaksi`, `Lokasi` - dao (antarmuka): `Dao`, `BarangDao`, `PeminjamDao`, `TransaksiDao`,
`LokasiDao`, `Transactor` - db (JDBC): `Database`, `JdbcDao`, `JdbcBarangDao`, `JdbcPeminjamDao`, `JdbcTransaksiDao`,
`JdbcLokasiDao`, `Schema`, `Konfigurasi`, `DriverLoader` - service: `InventoryService`, `ReportService`, `LokasiTree`,
`DataAwal` - viz: lihat atas - ui: `MainFrame`, `BarangForm`, `PeminjamForm`, `TransaksiForm`, `LaporanForm`,
`LokasiForm`, `GrafikForm` - `Main`.

## Tiga alur utama dan enam layar
1. **Master data** - barang, peminjam, lokasi (tambah/ubah/hapus/cari, tambah stok).
2. **Transaksi** - pinjam dan kembalikan (atomik, deteksi terlambat).
3. **Laporan** - stok, stok per lokasi, transaksi per periode, keterlambatan, grafik, ekspor CSV/PNG.

Layar: Kelola Barang, Kelola Peminjam, Transaksi, Laporan, Lokasi (pohon), Grafik - plus layar utama (dashboard).
Layar yang terbuka otomatis ter-update saat data berubah di layar lain.

## Pengujian
`uji/lab/*.java` (di luar proyek NetBeans): 182 pengecekan.

    ./uji.sh          # headless: service, rekursi, geometri treemap, render grafik, lapisan JDBC
    ./uji.sh gui      # + layar end-to-end (Linux: butuh xvfb-run); tangkapan layar di build/shots/

**Catatan keterbatasan uji:** lingkungan pembuatan tidak punya driver database, sehingga SQL belum pernah dijalankan
pada H2 sungguhan. Lapisan JDBC diuji dengan koneksi perekam (`RecordingJdbc`): urutan/nilai parameter, kecocokan kolom
dengan DDL, pemetaan baris-ke-objek, NULL, commit/rollback, dan pemuat driver (dengan jar driver palsu). Logika bisnis
dan layar diuji penuh dengan penyimpanan memori yang berperilaku seperti JDBC (salinan + rollback).
