const express = require('express');
const router = express.Router();
const {
    getAllMedicines,
    getMedicineById,
    createMedicine,
    updateMedicine,
    deleteMedicine
} = require('../controllers/medicineController');
const { authenticateToken, authorizeRole } = require('../middleware/auth');

// Public routes (authenticated users only)
router.get('/', authenticateToken, getAllMedicines);
router.get('/:id', authenticateToken, getMedicineById);

// Admin and pharmacist only routes
router.post('/', authenticateToken, authorizeRole('admin', 'pharmacist'), createMedicine);
router.put('/:id', authenticateToken, authorizeRole('admin', 'pharmacist'), updateMedicine);
router.delete('/:id', authenticateToken, authorizeRole('admin'), deleteMedicine);

module.exports = router;