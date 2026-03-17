const express = require('express');
const pool = require('../config/db');
const { authenticate, authorizeTeacher, authorizeStudent } = require('../middleware/auth');

const router = express.Router();

const calculateGrade = (marks) => {
  if (marks >= 90) return 'O';
  if (marks >= 80) return 'E';
  if (marks >= 70) return 'A';
  if (marks >= 60) return 'B';
  if (marks >= 50) return 'C';
  if (marks >= 40) return 'D';
  return 'F';
};

// POST /api/results — Enter marks for a student (Teacher only)
router.post('/', authenticate, authorizeTeacher, async (req, res) => {
  const connection = await pool.getConnection();
  try {
    const { student_id, semester, marks_data } = req.body;
    // marks_data = [{ subject_name: 'Math', marks: 85 }, ...]

    if (!student_id || !semester || !marks_data || !Array.isArray(marks_data)) {
      return res.status(400).json({ message: 'student_id, semester, and marks_data array are required' });
    }

    await connection.beginTransaction();

    // Remove existing marks for this student and semester if any (for update)
    await connection.query('DELETE FROM results WHERE student_id = ? AND semester = ?', [student_id, semester]);

    for (const item of marks_data) {
      const grade = calculateGrade(item.marks);
      await connection.query(
        'INSERT INTO results (student_id, semester, subject_name, marks, total_marks, grade) VALUES (?, ?, ?, ?, ?, ?)',
        [student_id, semester, item.subject_name, item.marks, item.total_marks || 100, grade]
      );
    }

    await connection.commit();
    res.status(201).json({ message: 'Marks stored and grades calculated successfully' });
  } catch (err) {
    await connection.rollback();
    console.error(err);
    res.status(500).json({ message: 'Server error while storing marks' });
  } finally {
    connection.release();
  }
});

// GET /api/results/me — Get marks for logged-in student
router.get('/me', authenticate, authorizeStudent, async (req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT id, semester, subject_name, marks, total_marks, grade, created_at FROM results WHERE student_id = ? ORDER BY semester DESC, subject_name ASC',
      [req.user.id]
    );
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error fetching results' });
  }
});

// GET /api/results/student/:id — Get marks for a specific student (Teacher only)
router.get('/student/:id', authenticate, authorizeTeacher, async (req, res) => {
  try {
     // Optional: check department access if teacher belongs to a department
    const [rows] = await pool.query(
      'SELECT id, semester, subject_name, marks, total_marks, grade, created_at FROM results WHERE student_id = ? ORDER BY semester DESC, subject_name ASC',
      [req.params.id]
    );
    res.json(rows);
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error fetching results' });
  }
});

module.exports = router;
