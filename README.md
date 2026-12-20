# Siaga Bencana AIoT

Aplikasi Flutter untuk pencatatan pembacaan sensor bencana secara lokal. Data
riwayat memakai Hive (`pembacaanSensorBox`) dan ambang status disimpan dengan
SharedPreferences. Aplikasi dapat digunakan tanpa koneksi internet.

## Menjalankan

```shell
flutter pub get
flutter run
```

Dashboard menyediakan input pembacaan manual, tombol simulasi berkala (data
pertama dicatat saat simulasi dimulai, lalu setiap 30 detik sampai dihentikan),
status terkini, dan pintasan ke Riwayat Sensor serta Pengaturan Ambang.
Di halaman riwayat, gunakan ikon pensil untuk mengoreksi nilai dan geser baris ke
kiri untuk menghapusnya. Pengaturan ambang menerima nilai Waspada dan Siaga
terpisah untuk ketinggian air, curah hujan, dan pergeseran tanah. Nilai Siaga
harus lebih besar daripada nilai Waspada.

Ambang awal:

| Sensor | Waspada | Siaga |
| --- | ---: | ---: |
| Ketinggian air | 100 cm | 150 cm |
| Curah hujan | 50 mm/jam | 100 mm/jam |
| Pergeseran tanah | 5 mm | 10 mm |

## Pengujian

```shell
flutter test
flutter analyze
```
