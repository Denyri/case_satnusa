# UserConnect
Project ini dibuat untuk menampilkan direktori user dan postingan-postingannya. Dibangun full menggunakan Flutter.

## Demo Aplikasi
<img src="assets/GIFMVP.gif" width="250" />

## 1. Kenapa memilih Provider?
Di project ini, saya memilih Provider (ditambah ChangeNotifier) untuk mengurus State Management-nya. Alasannya:

- **Mudah digunakan** dan cocok untuk project ukuran kecil-menengah.
- **Kode lebih rapi**: Mudah memisahkan kode untuk UI dan kode untuk logika. Semua urusan pemanggilan API atau pengaturan status loading ditempatkan dalam file terpisah (contohnya seperti `user_provider.dart` dan `post_provider.dart`), sehingga file UI di folder Screen tetap bersih.
- **Re-render efisien**: Karena menggunakan widget `Consumer`, saya dapat menentukan bagian layar mana saja yang perlu digambar ulang saat data berubah. Hal ini menghindari kebutuhan untuk rebuild seluruh halaman menggunakan `setState` yang dapat mengurangi performa.

## 2. Alur Logika Aplikasinya
Aplikasi ini dibuat menggunakan arsitektur berlapis dan datanya mengalir satu arah saja agar mudah dilacak. Urutannya dari bawah ke atas seperti ini:

### A. Network Layer
Semua urusan koneksi internet dipusatkan di `api_service.dart` menggunakan package Dio (Singleton). Di sini diatur base URL-nya, timeout kalau internet lambat, dan logging.

### B. Data Layer (Repository / Service)
File seperti `api_service.dart` ini tugasnya murni buat berkomunikasi dengan internet. Dia bakal:
- Meminta data lewat client Dio.
- Menangkap balasan berupa JSON.
- Mengubah JSON itu jadi bentuk Objek (Model) yang gampang dibaca Dart.
- Menangkap error kalau misalkan internet lagi putus.

### C. Business Logic Layer (Provider)
Disini pusatnya logika bisnis bekerja. Provider menyimpan data sementara di memori HP. Misalnya pas mau nambahin post baru, `PostProvider` bakal:
- Melakukan **Optimistic UI Update**: Membuat post sementara dulu dan langsung ditampilkan di layar paling atas biar terasa cepat.
- Memberi tahu UI (`notifyListeners()`) untuk update tampilannya sekarang juga.
- Data dikirim diam-diam di background untuk dikirim ke server API.
- Jika API-nya gagal (error), post sementara tadi dihapus lagi dan UI diberitahu untuk menampilkan pesan error.

### D. UI Layer (Screen)
File-file di folder pages (seperti `home_page.dart`) ini hanya menampilkan apa yang diminta oleh Provider saja.
- Layar menggunakan `Consumer` untuk terus memantau state (status) data.
- Jika Provider memberitahu sedang Loading, layar akan menampilkan efek Shimmer.
- Jika Provider memberitahu sedang Error, layar akan menampilkan widget Error.
- Jika Provider memberitahu Success, data akan langsung disusun jadi Grid atau List. Kemudian jika ada tombol (Tambah, Edit, Hapus) yang diklik, UI hanya meneruskan kliknya ke Provider.

---
## Tangkapan Layar

**Home Screen & Shimmer Loading**
<p>
  <img src="assets/home.png" width="200" />
  <img src="assets/shimmer1.png" width="200" />
</p>

**Detail Page (Desain Kartu & Overflow)**
<p>
  <img src="assets/post.png" width="200" />
  <img src="assets/post1.png" width="200" />
</p>

**Empty State & Network Error**
<p>
  <img src="assets/clear%20user.png" width="200" />
  <img src="assets/clear%20post.png" width="200" />
  <img src="assets/no%20internet.png" width="200" />
  <img src="assets/no%20internet1.png" width="200" />
</p>

**Forms (Create & Edit)**
<p>
  <img src="assets/create.png" width="200" />
  <img src="assets/edit.png" width="200" />
</p>
