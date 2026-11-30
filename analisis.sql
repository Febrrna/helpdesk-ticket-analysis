-- =====================================================
-- Proyek : Analisis Kinerja Helpdesk & Kepuasan Pelanggan
-- Data   : Customer Support Ticket Dataset (Kaggle, data sintetis)
-- Tool   : Google BigQuery
-- Tabel  : helpdesk.tiket (8.469 baris)
-- =====================================================


-- Q1. Jumlah tiket per status
SELECT `Ticket Status`, COUNT(*) AS jumlah,
       ROUND(COUNT(*) * 100 / SUM(COUNT(*)) OVER (), 1) AS persen
FROM helpdesk.tiket
GROUP BY `Ticket Status`
ORDER BY jumlah DESC;
-- Hasil  : Pending 2.881 (34,0%), Open 2.819 (33,3%), Closed 2.769 (32,7%)
-- Insight: 67% tiket belum selesai -> backlog tinggi


-- Q2. 10 produk dengan tiket terbanyak
SELECT `Product Purchased`, COUNT(*) AS jumlah
FROM helpdesk.tiket
GROUP BY `Product Purchased`
ORDER BY jumlah DESC
LIMIT 10;
-- Hasil  : Canon EOS 240, GoPro Hero 228, Nest Thermostat 225 (teratas)
-- Insight: selisih antarproduk kecil, tidak ada produk yang jauh lebih bermasalah


-- Q3. Rata-rata CSAT & % pelanggan puas per channel
SELECT `Ticket Channel`,
       COUNT(*) AS tiket_closed,
       ROUND(AVG(CSAT_Angka), 2) AS rata_csat,
       ROUND(COUNTIF(CSAT_Angka >= 4) * 100 / COUNT(*), 1) AS persen_puas
FROM helpdesk.tiket
WHERE `Ticket Status` = 'Closed'
GROUP BY `Ticket Channel`
ORDER BY rata_csat DESC;
-- Hasil  : Chat tertinggi (3,08; 41,5% puas), Phone terendah (2,95)
-- Insight: kepuasan umumnya rendah, hanya +-40% pelanggan puas (rating 4-5)


-- Q4. Rata-rata durasi penyelesaian per prioritas (hanya data valid)
SELECT `Ticket Priority`,
       COUNT(*) AS jumlah,
       ROUND(AVG(TIMESTAMP_DIFF(`Time to Resolution`, `First Response Time`, MINUTE) / 60), 1) AS rata_durasi_jam
FROM helpdesk.tiket
WHERE `Time to Resolution` > `First Response Time`
GROUP BY `Ticket Priority`
ORDER BY rata_durasi_jam;
-- Hasil  : Critical 7,2 jam, Medium 7,2, Low 8,0, High 8,1
-- Insight: tiket Critical tidak jauh lebih cepat dari Low -> prioritas belum efektif


-- Q5. Tiket belum selesai (Open + Pending) per prioritas
SELECT `Ticket Priority`, COUNT(*) AS backlog
FROM helpdesk.tiket
WHERE `Ticket Status` != 'Closed'
GROUP BY `Ticket Priority`
ORDER BY backlog DESC;
-- Hasil  : Medium 1.498, Low 1.419, Critical 1.403, High 1.380 (total 5.700)
-- Insight: 1.403 tiket Critical masih menggantung -> perlu eskalasi


-- Q6. Data siap pakai untuk dashboard Looker Studio
--     (nama kolom dirapikan + kolom bantu is_closed & durasi_jam)
SELECT
  `Ticket ID`         AS ticket_id,
  `Product Purchased` AS produk,
  `Ticket Type`       AS jenis_tiket,
  `Ticket Status`     AS status,
  `Ticket Priority`   AS prioritas,
  `Ticket Channel`    AS channel,
  `Kelompok Umur`     AS kelompok_umur,
  CSAT_Angka          AS csat,
  CASE WHEN `Ticket Status` = 'Closed' THEN 1 ELSE 0 END AS is_closed,
  CASE WHEN `Time to Resolution` > `First Response Time`
       THEN TIMESTAMP_DIFF(`Time to Resolution`, `First Response Time`, MINUTE) / 60
  END AS durasi_jam
FROM helpdesk.tiket;
-- Hasil  : 8.469 baris, 10 kolom; durasi_jam terisi +-1.400 baris (data valid)
-- Dipakai: sebagai sumber data (custom query) dashboard Looker Studio