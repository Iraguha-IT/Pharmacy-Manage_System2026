const { pool } = require('../config/db');

// Get all medicines with pagination and search
const getAllMedicines = async (req, res) => {
    try {
        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 20;
        const offset = (page - 1) * limit;
        const search = req.query.search || '';
        const category = req.query.category || '';
        
        let query = `
            SELECT SQL_CALC_FOUND_ROWS 
                m.*,
                CASE 
                    WHEN m.expiry_date < CURDATE() THEN 'expired'
                    WHEN m.quantity <= m.reorder_level THEN 'low_stock'
                    ELSE 'good'
                END as stock_status
            FROM medicines m
            WHERE 1=1
        `;
        
        const params = [];
        
        if (search) {
            query += ` AND (m.name LIKE ? OR m.medicine_code LIKE ? OR m.generic_name LIKE ?)`;
            params.push(`%${search}%`, `%${search}%`, `%${search}%`);
        }
        
        if (category) {
            query += ` AND m.category = ?`;
            params.push(category);
        }
        
        query += ` ORDER BY m.created_at DESC LIMIT ? OFFSET ?`;
        params.push(limit, offset);
        
        const [medicines] = await pool.query(query, params);
        
        // Get total count
        const [total] = await pool.query('SELECT FOUND_ROWS() as total');
        
        res.json({
            success: true,
            data: medicines,
            pagination: {
                page,
                limit,
                total: total[0].total,
                totalPages: Math.ceil(total[0].total / limit)
            }
        });
    } catch (error) {
        console.error('Get medicines error:', error);
        res.status(500).json({ success: false, message: error.message });
    }
};

// Get single medicine by ID
const getMedicineById = async (req, res) => {
    try {
        const [medicines] = await pool.query(
            'SELECT * FROM medicines WHERE id = ?',
            [req.params.id]
        );
        
        if (medicines.length === 0) {
            return res.status(404).json({ 
                success: false, 
                message: 'Medicine not found' 
            });
        }
        
        res.json({
            success: true,
            data: medicines[0]
        });
    } catch (error) {
        console.error('Get medicine error:', error);
        res.status(500).json({ success: false, message: error.message });
    }
};

// Create new medicine
const createMedicine = async (req, res) => {
    try {
        const {
            medicine_code, name, generic_name, category, manufacturer,
            batch_number, expiry_date, quantity, reorder_level,
            unit_price, selling_price, prescription_required, description
        } = req.body;
        
        // Check if medicine code exists
        const [existing] = await pool.query(
            'SELECT id FROM medicines WHERE medicine_code = ?',
            [medicine_code]
        );
        
        if (existing.length > 0) {
            return res.status(400).json({ 
                success: false, 
                message: 'Medicine code already exists' 
            });
        }
        
        const [result] = await pool.query(
            `INSERT INTO medicines (
                medicine_code, name, generic_name, category, manufacturer,
                batch_number, expiry_date, quantity, reorder_level,
                unit_price, selling_price, prescription_required, description
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
            [medicine_code, name, generic_name, category, manufacturer,
             batch_number, expiry_date, quantity || 0, reorder_level || 10,
             unit_price, selling_price, prescription_required || false, description]
        );
        
        res.status(201).json({
            success: true,
            message: 'Medicine created successfully',
            id: result.insertId
        });
    } catch (error) {
        console.error('Create medicine error:', error);
        res.status(500).json({ success: false, message: error.message });
    }
};

// Update medicine
const updateMedicine = async (req, res) => {
    try {
        const id = req.params.id;
        
        // Check if medicine exists
        const [existing] = await pool.query(
            'SELECT id FROM medicines WHERE id = ?',
            [id]
        );
        
        if (existing.length === 0) {
            return res.status(404).json({ 
                success: false, 
                message: 'Medicine not found' 
            });
        }
        
        const updates = req.body;
        const fields = [];
        const values = [];
        
        // Build dynamic update query
        for (const [key, value] of Object.entries(updates)) {
            fields.push(`${key} = ?`);
            values.push(value);
        }
        
        values.push(id);
        
        await pool.query(
            `UPDATE medicines SET ${fields.join(', ')} WHERE id = ?`,
            values
        );
        
        res.json({
            success: true,
            message: 'Medicine updated successfully'
        });
    } catch (error) {
        console.error('Update medicine error:', error);
        res.status(500).json({ success: false, message: error.message });
    }
};

// Delete medicine
const deleteMedicine = async (req, res) => {
    try {
        const [result] = await pool.query(
            'DELETE FROM medicines WHERE id = ?',
            [req.params.id]
        );
        
        if (result.affectedRows === 0) {
            return res.status(404).json({ 
                success: false, 
                message: 'Medicine not found' 
            });
        }
        
        res.json({
            success: true,
            message: 'Medicine deleted successfully'
        });
    } catch (error) {
        console.error('Delete medicine error:', error);
        res.status(500).json({ success: false, message: error.message });
    }
};

module.exports = {
    getAllMedicines,
    getMedicineById,
    createMedicine,
    updateMedicine,
    deleteMedicine
};