// controllers/studentController.js
import {
    createStudent,
    getStudents,
    updateStudent,
    deleteStudent,
    searchStudentByName
} from "../models/studentModel.js";

// Ambil semua data siswa
export const getAllStudents = (req, res) => {
    getStudents((err, results) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(results);
    });
};

// Tambah siswa baru
export const addStudent = (req, res) => {
    createStudent(req.body, (err, results) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ message: "Student created", id: results.insertId });
    });
};

// Update data siswa
export const editStudent = (req, res) => {
    updateStudent(req.params.id, req.body, (err, results) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ message: "Student updated" });
    });
};

// Hapus siswa
export const removeStudent = (req, res) => {
    deleteStudent(req.params.id, (err, results) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ message: "Student deleted" });
    });
};

//Search Siswa
export const searchStudent = (req, res) => {
    const { name } = req.query; // ambil dari URL ?name=Ali
    searchStudentByName(name, (err, results) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json(results);
    });
};
