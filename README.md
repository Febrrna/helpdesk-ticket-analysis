# Helpdesk Ticket Analysis

Analisis end-to-end data tiket customer support: **data cleaning di Google Sheets → analisis SQL di BigQuery → dashboard interaktif di Looker Studio.**

🔗 **Dashboard live:** [Dashboard Kinerja Helpdesk](https://lookerstudio.google.com/reporting/face665f-1600-4216-9ba0-4a10f1774a7f)
📄 **Versi PDF:** [Dashboard_Kinerja_Helpdesk.pdf](Dashboard_Kinerja_Helpdesk.pdf)

---

## Latar Belakang

Tim helpdesk perlu tahu tiga hal: berapa banyak tiket yang masih menumpuk (backlog), seberapa puas pelanggan, dan berapa lama tiket diselesaikan. Proyek ini menjawab ketiga pertanyaan itu dari 8.469 tiket support.

**Pertanyaan bisnis:**
1. Berapa backlog tiket, dan prioritas mana yang paling menumpuk?
2. Bagaimana tingkat kepuasan pelanggan (CSAT), dan apakah berbeda per channel atau kelompok umur?
3. Berapa lama tiket diselesaikan, dan apakah tiket prioritas tinggi diselesaikan lebih cepat?

## Dataset

- **Sumber:** Customer Support Ticket Dataset (Kaggle), data **sintetis**
- **Ukuran:** 8.469 baris, 17 kolom (ID tiket, umur, produk, jenis tiket, status, prioritas, channel, waktu respons, waktu penyelesaian, rating CSAT, dll.)

## Alur Kerja

| Tahap | Tools | Yang dilakukan |
|---|---|---|
| 1. Cleaning | Google Sheets | Membuat kolom turunan, memvalidasi timestamp, merapikan teks |
| 2. Analisis | BigQuery (SQL) | 6 query untuk menjawab pertanyaan bisnis dan menyiapkan data dashboard |
| 3. Visualisasi | Looker Studio | Dashboard 3 halaman: Ringkasan, Kepuasan, Penyelesaian |

### 1. Data Cleaning (Google Sheets)

- **Durasi (jam):** dihitung dari selisih *Time to Resolution* dan *First Response Time*
- **Validasi timestamp:** durasi negatif ditandai *Invalid*. Sekitar 49% baris punya timestamp tidak valid, sehingga dikecualikan dari analisis durasi.
- **Deskripsi tiket:** placeholder `{product_purchased}` diganti dengan nama produk asli
- **Kelompok umur:** umur dikelompokkan menjadi 18-25, 26-35, 36-45, 46-55, 56+
- **CSAT numerik:** rating dikonversi ke angka (hanya ada untuk tiket berstatus Closed)

### 2. Analisis SQL (BigQuery)

Semua query ada di [`analisis.sql`](analisis.sql). Query terakhir (Q6) menyiapkan tabel siap pakai untuk dashboard:

```sql
SELECT `Ticket ID` AS ticket_id, `Product Purchased` AS produk, `Ticket Type` AS jenis_tiket,
  `Ticket Status` AS status, `Ticket Priority` AS prioritas, `Ticket Channel` AS channel,
  `Kelompok Umur` AS kelompok_umur, CSAT_Angka AS csat,
  CASE WHEN `Ticket Status` = 'Closed' THEN 1 ELSE 0 END AS is_closed,
  CASE WHEN `Time to Resolution` > `First Response Time`
       THEN TIMESTAMP_DIFF(`Time to Resolution`, `First Response Time`, MINUTE) / 60 END AS durasi_jam
FROM helpdesk.tiket;
```

### 3. Dashboard (Looker Studio)

| Halaman | Isi |
|---|---|
| **Ringkasan** | Total tiket, backlog, komposisi status, backlog per prioritas, top 10 produk |
| **Kepuasan** | CSAT rata-rata, % pelanggan puas/tidak puas, distribusi rating, CSAT per channel & umur |
| **Penyelesaian** | Rata-rata, median, dan sebaran durasi penyelesaian per prioritas, channel, jenis tiket |

![Ringkasan](screenshots/ringkasan.png)
![Kepuasan](screenshots/kepuasan.png)
![Penyelesaian](screenshots/penyelesaian.png)

---

## Insight Utama

1. **Backlog sangat tinggi.** 5.700 dari 8.469 tiket (67%) belum selesai. Hanya 2.769 tiket berstatus Closed.
2. **Kepuasan pelanggan terbelah dua.** 39,3% pelanggan puas (rating 4–5) dan 39,8% tidak puas (rating 1–2), dengan rata-rata CSAT 2,99 dari 5.
3. **Channel dan umur tidak memengaruhi kepuasan.** Rata-rata CSAT di semua channel dan kelompok umur berkisar
