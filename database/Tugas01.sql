-- Alias yang dipakai
-- kodeKelamin = kkel
-- kodeKota = kkot
-- kodesatuan = ksat
-- pelanggan = pel
-- produk = prod
-- penjualan = p 

-- Buat database
CREATE DATABASE IF NOT EXISTS dbWarung;
USE dbWarung;

-- Hapus tabel jika sudah ada (untuk development)
DROP TABLE IF EXISTS detailPenjualan;
DROP TABLE IF EXISTS penjualan;
DROP TABLE IF EXISTS produk;
DROP TABLE IF EXISTS pelanggan;
DROP TABLE IF EXISTS kodeSatuan;
DROP TABLE IF EXISTS kodeKota;
DROP TABLE IF EXISTS kodeKelamin;	

-- Tabel kode-kode dulu supaya foreign key bisa dibuat
CREATE TABLE kodeKelamin (
    kodeKelamin INT PRIMARY KEY,
    kelamin VARCHAR(10) NOT NULL
);

CREATE TABLE kodeKota (
    kodeKota INT PRIMARY KEY,
    kota VARCHAR(30) NOT NULL
);

CREATE TABLE kodeSatuan (
    kodeSatuan INT PRIMARY KEY,
    satuan VARCHAR(10) NOT NULL
);

-- Tabel utama
CREATE TABLE pelanggan (
    kodePelanggan VARCHAR(5) PRIMARY KEY,
    nama VARCHAR(20) NOT NULL,
    kelamin INT NOT NULL,
    alamat VARCHAR(30) NOT NULL,
    kota INT NOT NULL,
    FOREIGN KEY (kelamin) REFERENCES kodeKelamin(kodeKelamin),
    FOREIGN KEY (kota) REFERENCES kodeKota(kodeKota)
);

CREATE TABLE produk (
    kodeProduk VARCHAR(5) PRIMARY KEY,
    nama VARCHAR(25) NOT NULL,
    kodeSatuan INT NOT NULL,
    stok INT NOT NULL DEFAULT 0 CHECK (stok >= 0),
    harga INT NOT NULL DEFAULT 0 CHECK (harga >= 0),
    FOREIGN KEY (kodeSatuan) REFERENCES kodeSatuan(kodeSatuan)
);

CREATE TABLE penjualan (
    nomorJual VARCHAR(10) PRIMARY KEY,
    tanggalJual DATE NOT NULL,
    kodePelanggan VARCHAR(5) NOT NULL,
    totalHarga INT DEFAULT 0,
    FOREIGN KEY (kodePelanggan) REFERENCES pelanggan(kodePelanggan)
);

CREATE TABLE detailPenjualan (
    nomorJual VARCHAR(10),
    kodeProduk VARCHAR(5),
    jumlah INT NOT NULL CHECK (jumlah > 0),
    hargaSatuan INT NOT NULL CHECK (hargaSatuan >= 0),
    subtotal INT NOT NULL DEFAULT 0,
    PRIMARY KEY (nomorJual, kodeProduk),
    FOREIGN KEY (nomorJual) REFERENCES penjualan(nomorJual) ON DELETE CASCADE,
    FOREIGN KEY (kodeProduk) REFERENCES produk(kodeProduk)
);

-- Insert data kode-kode
INSERT INTO kodeKelamin VALUES
(1, 'Pria'),
(2, 'Wanita');

INSERT INTO kodeKota VALUES
(1, 'Jakarta'),
(2, 'Bandung'),
(3, 'Surabaya');

INSERT INTO kodeSatuan VALUES
(1, 'Bungkus'),
(2, 'Pak'),
(3, 'Botol');

-- Insert data pelanggan
INSERT INTO pelanggan VALUES
('PLG01','Mohamad',1,'Priok',1),
('PLG02','Naufal',1,'Cilincing',1),
('PLG03','Atila',1,'Bojongsoang',2),
('PLG04','Tsalsa',2,'Buah Batu',2),
('PLG05','Damay',2,'Gubeng',3),
('PLG06','Tsany',1,'Darmo',3),
('PLG07','Nabila',2,'Lebak Bulus',1);

-- Insert data produk
INSERT INTO produk VALUES
('P001','Indomie',1,10,3000),
('P002','Roti',2,3,18000),
('P003','Kecap',3,8,4700),
('P004','Saos Tomat',3,8,5800),
('P005','Bihun',1,5,3500),
('P006','Sikat Gigi',2,5,15000),
('P007','Pasta Gigi',2,7,10000),
('P008','Saos Sambal',3,5,7300);

-- Insert data penjualan
INSERT INTO penjualan (nomorJual, tanggalJual, kodePelanggan) VALUES
('J001','2025-09-08','PLG03'),
('J002', '2025-09-08','PLG07'),
('J003', '2025-09-09','PLG02'),
('J004', '2025-09-10','PLG05');

-- Insert data detail penjualan dengan harga satuan dan subtotal
INSERT INTO detailPenjualan VALUES
('J001','P001',2,3000,6000),
('J001','P003',1,4700,4700),
('J001','P004',1,5800,5800),
('J001','P006',3,15000,45000),
('J001','P007',1,10000,10000),
('J003','P001',5,3000,15000),
('J003','P004',2,5800,11600),
('J003','P008',2,7300,14600),
('J003','P003',1,4700,4700),
('J004','P002',3,18000,54000),
('J004','P004',2,5800,11600),
('J004','P008',2,7300,14600),
('J004','P006',2,15000,30000),
('J004','P007',1,10000,10000);

-- Update total harga di tabel penjualan
UPDATE penjualan p SET totalHarga = (
    SELECT SUM(subtotal) 
    FROM detailPenjualan dp 
    WHERE dp.nomorJual = p.nomorJual
);

-- Buat view untuk laporan penjualan lengkap
CREATE VIEW viewLaporanPenjualan AS
SELECT 
    p.nomorJual,
    p.tanggalJual,
    pel.nama AS namaPelanggan,
    prod.nama AS namaProduk,
    dp.jumlah,
    dp.hargaSatuan,
    dp.subtotal,
    p.totalHarga
FROM penjualan p
JOIN pelanggan pel ON p.kodePelanggan = pel.kodePelanggan
JOIN detailPenjualan dp ON p.nomorJual = dp.nomorJual
JOIN produk prod ON dp.kodeProduk = prod.kodeProduk
ORDER BY p.tanggalJual, p.nomorJual;

-- View Jenis Kelamin 
create view viewJenisKelamin as
select
	pel.nama as NamaPelanggan,
	kkel.kelamin as JenisKelamin
from pelanggan pel
join kodeKelamin kkel on pel.kelamin=kkel.kodeKelamin;

select * from viewJenisKelamin;

-- Buat stored procedure untuk menambah penjualan
DELIMITER //
CREATE PROCEDURE TambahPenjualan(
    IN p_nomorJual VARCHAR(10),
    IN p_tanggalJual DATE,
    IN p_kodePelanggan VARCHAR(5)
)
BEGIN
    INSERT INTO penjualan (nomorJual, tanggalJual, kodePelanggan) 
    VALUES (p_nomorJual, p_tanggalJual, p_kodePelanggan);
END //
DELIMITER ;

select * from penjualan;

-- Buat stored procedure untuk menambah detail penjualan
DELIMITER //
CREATE PROCEDURE TambahDetailPenjualan(
    IN p_nomorJual VARCHAR(10),
    IN p_kodeProduk VARCHAR(5),
    IN p_jumlah INT
)
BEGIN
    DECLARE v_hargaSatuan INT;
    DECLARE v_subtotal INT;
    
    -- Ambil harga satuan dari tabel produk
    SELECT harga INTO v_hargaSatuan FROM produk WHERE kodeProduk = p_kodeProduk;
    SET v_subtotal = v_hargaSatuan * p_jumlah;
    
    -- Insert detail penjualan
    INSERT INTO detailPenjualan (nomorJual, kodeProduk, jumlah, hargaSatuan, subtotal) 
    VALUES (p_nomorJual, p_kodeProduk, p_jumlah, v_hargaSatuan, v_subtotal);
    
    -- Update total harga di tabel penjualan
    UPDATE penjualan SET totalHarga = (
        SELECT SUM(subtotal) FROM detailPenjualan WHERE nomorJual = p_nomorJual
    ) WHERE nomorJual = p_nomorJual;
    
    -- Update stok produk
    UPDATE produk SET stok = stok - p_jumlah WHERE kodeProduk = p_kodeProduk;
END //
DELIMITER ;

-- Query untuk melihat hasil
SELECT 'Data berhasil dibuat!' AS status;
SELECT * FROM viewLaporanPenjualan;

-- Tambah penjualan baru
-- CALL TambahPenjualan('J005', '2025-09-11', 'PLG01');
-- CALL TambahDetailPenjualan('J005', 'P001', 3);

-- Lihat laporan
SELECT * FROM viewLaporanPenjualan;

-- Tambah Produk
delimiter //
create procedure tambahProduk(
	in prod_kodeProduk varchar(10),
    in prod_nama varchar(25),
    in prod_kodeSatuan int,
    in prod_stok int,
    in prod_harga int
) 
begin
	insert into produk values (prod_kodeProduk, prod_nama, prod_kodeSatuan, prod_stok, prod_harga);
    select * from produk;
end //
delimiter ;

-- cara tambah produk
-- CALL tambahProduk('P009', 'Mie Ayam', 1, 15, 4000);

-- Tambah Pelanggan
delimiter //
create procedure tambahPelanggan (
	in pel_kodePelanggan varchar(5),
    in pel_nama varchar(25),
    in pel_kelamin int,
    in pel_alamat varchar(25),
    in pel_kota int
)
begin
	insert into pelanggan values (pel_kodePelanggan, pel_nama, pel_kelamin, pel_alamat, pel_kota);
    select * from pelanggan;
end //
delimiter ;

-- cara tambah pelanggan
-- CALL tambahPelanggan('PLG08', 'Budi', 1, 'Menteng', 1);

-- Hapus Pelanggan
DELIMITER //
CREATE PROCEDURE hapusPelanggan(
    IN kode VARCHAR(5)
)
BEGIN
    DELETE FROM pelanggan WHERE kodePelanggan = kode;
    SELECT 'Pelanggan berhasil dihapus!' AS pesan;
END //
DELIMITER ; 

HAPUS PRODUK  
DELIMITER //
CREATE PROCEDURE hapusProduk(
    IN kode VARCHAR(5)
)
BEGIN
    DELETE FROM produk WHERE kodeProduk = kode;
    SELECT 'Produk berhasil dihapus!' AS pesan;
END //
DELIMITER ;

HAPUS PENJUALAN
DELIMITER //
CREATE PROCEDURE hapusPenjualan(
    IN nomor VARCHAR(10)
)
BEGIN
    DELETE FROM detailPenjualan WHERE nomorJual = nomor;
    DELETE FROM penjualan WHERE nomorJual = nomor;
    SELECT 'Penjualan berhasil dihapus!' AS pesan;
END //
DELIMITER ;

-- cara pakai hapus
-- CALL hapusPelanggan('PLG08');
-- CALL hapusProduk('P009');
-- CALL hapusPenjualan('J001');

-- HITUNG TOTAL PENJUALAN HARI INI
DELIMITER //
CREATE FUNCTION hitungPenjualanHariIni()
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE total INT DEFAULT 0;
    SELECT IFNULL(SUM(totalHarga), 0) INTO total 
    FROM penjualan 
    WHERE tanggalJual = CURDATE();
    RETURN total;
END //
DELIMITER ;

-- cara jalanin fungsi hitung penjualan hari ini
select hitungPenjualanHariIni()

-- HITUNG TOTAL PENJUALAN PER PELANGGAN
DELIMITER //
CREATE FUNCTION hitungPenjualanPelanggan(kode VARCHAR(5))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE total INT DEFAULT 0;
    SELECT IFNULL(SUM(totalHarga), 0) INTO total 
    FROM penjualan 
    WHERE kodePelanggan = kode;
    RETURN total;
END //
DELIMITER ;

-- cara jalanin fungsi penjualan pelanggan
select hitungPenjualanPelanggan('PLG03');

delimiter //
create FUNCTION hitungTransaksiBulan(tahun INT, bulan INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE jumlah INT DEFAULT 0;
    SELECT COUNT(*) INTO jumlah 
    FROM penjualan 
    WHERE YEAR(tanggalJual) = tahun AND MONTH(tanggalJual) = bulan;
    RETURN jumlah;
END //
delimiter ;
SELECT hitungTransaksiBulan(2025, 9);

-- HITUNG TOTAL PENJUALAN PRODUK TERTENTU
DELIMITER //
CREATE FUNCTION hitungPenjualanProduk(kode VARCHAR(5))
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE total INT DEFAULT 0;
    SELECT IFNULL(SUM(jumlah), 0) INTO total 
    FROM detailPenjualan 
    WHERE kodeProduk = kode;
    RETURN total;
END //
DELIMITER ;

select * from detailPenjualan;
select hitungPenjualanProduk('P003');

-- PROCEDURE CARI PENJUALAN BERDASARKAN KOLOM
DELIMITER //
CREATE PROCEDURE cariPenjualan(
    IN pilihan INT,
    IN nilai VARCHAR(20)
)
BEGIN
    IF pilihan = 1 THEN
        -- Cari berdasarkan nomor jual
        SELECT * FROM penjualan WHERE nomorJual LIKE CONCAT('%', nilai, '%');
    ELSEIF pilihan = 2 THEN
        -- Cari berdasarkan tanggal
        SELECT * FROM penjualan WHERE tanggalJual = nilai;
    ELSEIF pilihan = 3 THEN
        -- Cari berdasarkan kode pelanggan
        SELECT * FROM penjualan WHERE kodePelanggan = nilai;
    ELSE
        SELECT 'Pilihan tidak valid! (1=nomor, 2=tanggal, 3=pelanggan)' AS pesan;
    END IF;
END //
DELIMITER ;

-- CARI PENJUALAN
CALL cariPenjualan(1, 'J001');              -- Cari berdasarkan nomor
CALL cariPenjualan(2, '2025-09-08');        -- Cari berdasarkan tanggal  
CALL cariPenjualan(3, 'PLG03');             -- Cari berdasarkan pelanggan