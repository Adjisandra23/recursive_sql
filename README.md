# Recursive SQL vs Self Join

Dokumen ini menjelaskan konsep **Recursive CTE** dan **Self Join** di SQL dengan bahasa yang lebih ringkas, runtut, dan mudah dipahami, dilengkapi contoh kasus struktur organisasi.

---

## Apa itu Recursive di SQL?

**Recursive SQL** adalah teknik query yang memungkinkan sebuah query **memanggil hasilnya sendiri** sampai kondisi tertentu terpenuhi.

Teknik ini sangat cocok untuk data yang berbentuk **hierarki (bertingkat)**, seperti:

* Struktur organisasi (boss → manager → staff)
* Kategori & sub-kategori
* Folder & subfolder
* Komentar bertingkat (reply → reply lagi)

Di SQL, recursive biasanya digunakan melalui **Recursive CTE (Common Table Expression)** dengan keyword:

```sql
WITH RECURSIVE
```

---

## Konsep Dasar Recursive CTE

Recursive CTE **selalu memiliki dua bagian utama**:

### 1. Anchor Query

* Titik awal (root)
* Menentukan baris pertama yang akan diproses
* Biasanya data dengan `parent_id IS NULL`

### 2. Recursive Query

* Bagian yang memanggil CTE itu sendiri
* Digunakan untuk mengambil data level berikutnya

### Struktur Umum

```sql
WITH RECURSIVE nama_cte AS (
    -- 1. Anchor Query
    SELECT ...
    FROM ...
    WHERE ...

    UNION ALL

    -- 2. Recursive Query
    SELECT ...
    FROM ...
    JOIN nama_cte ON kondisi
)
SELECT * FROM nama_cte;
```

---

## Contoh Kasus: Struktur Organisasi PKM

Misalkan kita punya tabel `pkm`:

| id | nama                          | leader_id |
| -- | ----------------------------- | --------- |
| 1  | Raditia Vindua, S.Si., M.Kom  | NULL      |
| 2  | Iis Istiqomah, S.Kom., M.Kom  | 1         |
| 3  | Adji Komara Sandra            | 2         |
| 4  | Arsad Frahmana                | 3         |
| 5  | Andini Rizki Puswari          | 3         |
| 6  | Fadil Zaelani                 | 3         |
| 7  | Listiawati Ningsih            | 3         |
| 8  | Muhammad Nurachman Musyaffa   | 3         |
| 9  | Muhammad Khalifatul Ardi      | 3         |
| 10 | Nazwa Nurhaliza               | 3         |
| 11 | Philip Dimas Baskara Prayesti | 3         |
| 12 | Rendy Aditya                  | 3         |

📌 `leader_id` menunjuk ke `id` atasannya.

---

## Contoh Recursive: Menampilkan Level Hierarki

Tujuan: **menampilkan struktur organisasi dari atas ke bawah**.

```sql
WITH RECURSIVE struktur_pkm AS (
    SELECT
        id,
        nama,
        leader_id,
        1 AS level
    FROM pkm
    WHERE leader_id IS NULL

    UNION ALL

    SELECT
        p.id,
        p.nama,
        p.leader_id,
        s.level + 1 AS level
    FROM pkm p
    JOIN struktur_pkm s
        ON p.leader_id = s.id
)
SELECT * FROM struktur_pkm;
```

### Contoh Hasil

| id | nama                         | leader_id | level |
| -- | ---------------------------- | --------- | ----- |
| 1  | Raditia Vindua, S.Si., M.Kom | NULL      | 1     |
| 2  | Iis Istiqomah, S.Kom., M.Kom | 1         | 2     |
| 3  | Adji Komara Sandra           | 2         | 3     |
| 4  | Arsad Frahmana               | 3         | 4     |
| 5  | Andini Rizki Puswari         | 3         | 4     |

---

## Recursive dengan Path Atasan

Menampilkan **jalur lengkap dari atasan ke bawahan**:

```sql
WITH RECURSIVE struktur_pkm AS (
    SELECT
        id,
        nama,
        leader_id,
        CAST(nama AS TEXT) AS path_atasan
    FROM pkm
    WHERE leader_id IS NULL

    UNION ALL

    SELECT
        p.id,
        p.nama,
        p.leader_id,
        CAST(s.path_atasan || ' -> ' || p.nama AS TEXT)
    FROM pkm p
    JOIN struktur_pkm s
        ON p.leader_id = s.id
)
SELECT * FROM struktur_pkm;
```

### Contoh Hasil

| id | nama                         | path_atasan                                                                                       |
| -- | ---------------------------- | ------------------------------------------------------------------------------------------------- |
| 1  | Raditia Vindua, S.Si., M.Kom | Raditia Vindua, S.Si., M.Kom                                                                      |
| 2  | Iis Istiqomah, S.Kom., M.Kom | Raditia Vindua, S.Si., M.Kom → Iis Istiqomah, S.Kom., M.Kom                                       |
| 3  | Adji Komara Sandra           | Raditia Vindua, S.Si., M.Kom → Iis Istiqomah, S.Kom., M.Kom → Adji Komara Sandra                  |
| 4  | Arsad Frahmana               | Raditia Vindua, S.Si., M.Kom → Iis Istiqomah, S.Kom., M.Kom → Adji Komara Sandra → Arsad Frahmana |

---

## Apa itu Self Join?

**Self Join** adalah teknik join di mana sebuah tabel digabungkan **dengan dirinya sendiri**.

Self join cocok digunakan jika:

* Kedalaman hierarki **sudah diketahui**
* Jumlah level **tetap dan terbatas**

### Contoh Self Join (1 Level)

```sql
SELECT
    p1.id,
    p1.nama,
    p1.leader_id,
    p2.nama AS nama_atasan
FROM pkm p1
LEFT JOIN pkm p2
    ON p1.leader_id = p2.id;
```

### Contoh Hasil

| id | nama                         | leader_id | nama_atasan                  |
| -- | ---------------------------- | --------- | ---------------------------- |
| 1  | Raditia Vindua, S.Si., M.Kom | NULL      | NULL                         |
| 2  | Iis Istiqomah, S.Kom., M.Kom | 1         | Raditia Vindua, S.Si., M.Kom |
| 3  | Adji Komara Sandra           | 2         | Iis Istiqomah, S.Kom., M.Kom |
| 4  | Arsad Frahmana               | 3         | Adji Komara Sandra           |

---

## Self Join dengan Banyak Level

Jika hierarki bertambah (misalnya 3 level), maka query juga harus ditambah:

```sql
SELECT
    p1.id,
    p1.nama,
    p1.leader_id,
    p2.nama AS atasan_1,
    p3.nama AS atasan_2
FROM pkm p1
LEFT JOIN pkm p2 ON p1.leader_id = p2.id
LEFT JOIN pkm p3 ON p2.leader_id = p3.id;
```

---

## Perbandingan Langsung

| Aspek         | Self Join                     | Recursive CTE                   |
| ------------- | ----------------------------- | ------------------------------- |
| Konsep        | Join tabel ke dirinya sendiri | Query memanggil dirinya sendiri |
| Kedalaman     | Tetap                         | Dinamis                         |
| Fleksibilitas | Rendah                        | Tinggi                          |
| Perawatan     | Sulit                         | Mudah                           |
| Use case      | Relasi sederhana              | Hierarki kompleks               |

---

## Kesimpulan

* **Self Join** cocok untuk struktur sederhana dan pasti
* **Recursive CTE** cocok untuk struktur hierarki yang dinamis dan kompleks

Gunakan teknik sesuai kebutuhan struktur data, bukan panjang query.

---

<p align="center">© Adji Komara Sandra</p>
