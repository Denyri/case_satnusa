# UserConnect

Aplikasi ini merupakan solusi untuk *Technical Assessment: Mobile Developer Intern* di PT SAT NUSAPERSADA TBK. Proyek ini mendemonstrasikan penguasaan pengembangan antarmuka interaktif dan manajemen data (CRUD) menggunakan REST API dari [JSONPlaceholder](https://jsonplaceholder.typicode.com/).

![Demo Aplikasi](assets/GIFMVP.gif)
---

## 1. Mengapa Menggunakan Provider?

Sebagai pengelola *State Management*, saya memutuskan untuk mengandalkan pustaka **Provider** (dikombinasikan dengan `ChangeNotifier`). Pemilihan ini didasarkan pada beberapa alasan utama:

1. **Simpel dan Tepat Guna:** Sangat ideal dan efisien untuk struktur proyek berskala kecil hingga menengah.
2. **Kerapian Struktur Kode:** Membantu memisahkan antara kode tampilan (UI) dan otak aplikasi (logika bisnis). Seluruh proses pengambilan data API maupun kontrol status *loading* diisolasi ke dalam kelas tersendiri (seperti `user_provider.dart` dan `post_provider.dart`). Hasilnya, komponen UI yang ada di dalam folder halaman (*pages/screens*) menjadi jauh lebih bersih.
3. **Optimasi Rendering (Re-render Efisien):** Melalui *widget* `Consumer`, saya bisa menargetkan secara spesifik bagian layar mana saja yang perlu digambar ulang saat terjadi perubahan data. Pendekatan ini mencegah *rebuild* halaman secara menyeluruh (*brute-force* menggunakan `setState`), sehingga performa aplikasi tetap maksimal.

---

## 2. Arsitektur dan Alur Logika Aplikasi

Aplikasi ini dirancang menggunakan pendekatan arsitektur berlapis (*Layered Architecture*), di mana aliran data berjalan satu arah agar proses perbaikannya (*debugging*) lebih mudah ditelusuri. Urutan lapisannya dari level terbawah hingga teratas adalah sebagai berikut:

### A. Network & Data Layer (Service/Repository)
Pusat komunikasi dengan dunia luar (internet) disatukan di dalam file `api_service.dart`. File ini murni bertugas menangani koneksi dan *request* HTTP menggunakan *package* **Dio** (*Singleton pattern*). Tugas spesifik lapisan ini meliputi:
- Meminta data (*fetching*) melalui *client* Dio.
- Menangkap balasan dari server (berupa *raw JSON*).
- Mem- *parsing* JSON tersebut menjadi Objek Model Dart agar mudah dikelola oleh aplikasi.
- Mengelola interupsi atau pesan *error* apabila koneksi terputus.

### B. Business Logic Layer (Provider)
Lapisan ini adalah jantung dari logika aplikasi. Provider bertugas memegang data sementara di dalam memori perangkat. Sebagai contoh, ketika pengguna mencoba menyimpan postingan baru, inilah yang dilakukan oleh `PostProvider`:
- **Optimistic UI Update:** Membuat objek data sementara dan langsung menyelipkannya di urutan teratas daftar layar. Hal ini memberikan ilusi kepada *user* bahwa proses berjalan seketika (sangat cepat).
- Memanggil `notifyListeners()` untuk memaksa UI segera memperbarui diri.
- Secara paralel (di belakang layar), data aslinya dikirimkan ke server API.
- Apabila terjadi *error* pada API, data sementara tadi akan dicabut dan UI diinstruksikan untuk memunculkan notifikasi kegagalan (*Feedback*).

### C. UI Layer (Screen/View)
File-file komponen di dalam folder *pages* (contohnya layar daftar *user* atau layar detail) bekerja secara pasif—mereka hanya me-render apa yang diperintahkan oleh Provider.
- Komponen menggunakan `Consumer` untuk terus "menguping" status data terkini.
- Apabila Provider memberikan sinyal *Loading*, UI menampilkan efek animasi kerangka (*Shimmer*).
- Jika ada sinyal *Error*, UI akan me-render *widget* penanganan *error*.
- Begitu berstatus *Success*, data langsung disusun dan dirender ke dalam bentuk daftar (*List* atau *Grid*). Interaksi seperti klik tombol (Tambah, Edit, Hapus) di layar tidak diproses di sini, melainkan hanya diteruskan kembali ke lapisan Provider.

---

## 3. Tangkapan Layar & Kreativitas UI/UX

Untuk menjawab tantangan kreativitas antarmuka, aplikasi ini sengaja menanggalkan templat warna biru *default* Material Design. Sebagai gantinya, aplikasi ini mengusung estetika visual **Modern Gamified / Neo-Cyberpunk Dark Mode** dengan kombinasi warna tajam, garis neon, dan *padding* yang proporsional. 

Aspek UI/UX juga dilengkapi dengan penanganan kondisi *error* yang manusiawi serta *TextOverflow* yang kokoh.

1. **Home Screen & Efek Animasi Shimmer Loading:** 
   ![Home Screen](assets/home.png)
   <br>
   ![Shimmer Loading](assets/shimmer1.png)

2. **Detail Page (Desain Kartu & Penanganan Overflow Teks):** 
   ![Post Page](assets/post.png)
   <br>
   ![Post Detail Page](assets/post1.png)

3. **Empty State & Penanganan Jaringan Terputus (Network Error):** 
   ![Empty User State](assets/clear%20user.png)
   <br>
   ![Empty Post State](assets/clear%20post.png)
   <br>
   ![No Internet State 1](assets/no%20internet.png)
   <br>
   ![No Internet State 2](assets/no%20internet1.png)

4. **Bottom Sheet Form & Visual Feedback (Snackbar):** 
   ![Create Form](assets/create.png)
   <br>
   ![Edit Form](assets/edit.png)
