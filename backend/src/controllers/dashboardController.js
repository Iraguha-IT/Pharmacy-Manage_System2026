const { pool } = require('../config/db');

// Get dashboard statistics
const getStats = async (req, res) => {
    try {
        // Total medicines count
        const [totalMedicines] = await pool.query(
            'SELECT COUNT(*) as count FROM medicines WHERE status = "active"'
        );
        
        // Low stock count
        const [lowStock] = await pool.query(
            'SELECT COUNT(*) as count FROM medicines WHERE quantity <= reorder_level AND status = "active"'
        );
        
        // Today's sales
        const [todaySales] = await pool.query(
            `SELECT COALESCE(SUM(total_amount), 0) as total 
             FROM sales 
             WHERE DATE(sale_date) = CURDATE() AND payment_status = 'paid'`
        );
        
        // Monthly revenue
        const [monthlyRevenue] = await pool.query(
            `SELECT COALESCE(SUM(total_amount), 0) as total 
             FROM sales 
             WHERE MONTH(sale_date) = MONTH(CURDATE()) 
             AND YEAR(sale_date) = YEAR(CURDATE())
             AND payment_status = 'paid'`
        );
        
        res.json({
            success: true,
            data: {
                totalMedicines: totalMedicines[0].count,
                lowStock: lowStock[0].count,
                todaySales: parseFloat(todaySales[0].total),
                monthlyRevenue: parseFloat(monthlyRevenue[0].total)
            }
        });
    } catch (error) {
        console.error('Stats error:', error);
        res.status(500).json({ success: false, message: error.message });
    }
};

// Get sales chart data
const getSalesChart = async (req, res) => {
    try {
        const [data] = await pool.query(
            `SELECT 
                DATE(sale_date) as date,
                COUNT(*) as transactions,
                SUM(total_amount) as sales
             FROM sales 
             WHERE sale_date >= DATE_SUB(CURDATE(), INTERVAL 7 DAY)
             GROUP BY DATE(sale_date)
             ORDER BY date ASC`
        );
        
        res.json({
            success: true,
            data: data
        });
    } catch (error) {
        console.error('Chart error:', error);
        res.status(500).json({ success: false, message: error.message });
    }
};

module.exports = { getStats, getSalesChart };