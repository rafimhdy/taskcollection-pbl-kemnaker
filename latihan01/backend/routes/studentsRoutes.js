// routes/studentRoute.js
import express from "express";
import {
    getAllStudents,
    addStudent,
    editStudent,
    removeStudent,
    searchStudent
} from "../controllers/studentsController.js";

const router = express.Router();

// GET → ambil semua data
router.get("/students", getAllStudents);

// POST → tambah data baru
router.post("/students", addStudent);

// PUT → update data berdasarkan id
router.put("/:id", editStudent);

// DELETE → hapus data berdasarkan id
router.delete("/:id", removeStudent);

// SEARCH
router.get("/students/search", searchStudent);


export default router;
