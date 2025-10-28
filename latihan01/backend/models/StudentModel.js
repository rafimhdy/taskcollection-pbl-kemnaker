import db from "../database.js";

// CREATE
export const createStudent = (data, callback) => {
    db.query(
        "INSERT INTO students (nama_siswa, alamat_siswa, tanggal_siswa, jurusan_siswa) VALUES (?, ?, ?, ?)",
        [data.nama_siswa, data.alamat_siswa, data.tanggal_siswa, data.jurusan_siswa],
        callback
    );
};

// READ
export const getStudents = (callback) => {
    db.query("SELECT * FROM students", callback);
};

// UPDATE
export const updateStudent = (id, data, callback) => {
    db.query(
        "UPDATE students SET nama_siswa=?, alamat_siswa=?, tanggal_siswa=?, jurusan_siswa=? WHERE id=?",
        [data.nama_siswa, data.alamat_siswa, data.tanggal_siswa, data.jurusan_siswa, id],
        callback
    );
};

// DELETE
export const deleteStudent = (id, callback) => {
    db.query("DELETE FROM students WHERE id=?", [id], callback);
};

// SEARCH
// Cari siswa berdasarkan nama
export const searchStudentByName = (name, callback) => {
    const query = "SELECT * FROM students WHERE nama_siswa LIKE ?";
    db.query(query, [`%${name}%`], (err, results) => {
        callback(err, results);
    });
};
