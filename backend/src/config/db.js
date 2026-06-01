const mysql = require('mysql2/promise');
const bcrypt = require('bcryptjs');
const dotenv = require('dotenv');

dotenv.config();

// Create connection pool
const pool = mysql.createPool({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'pharmacy_system',
    port: process.env.DB_PORT || 3306,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
    enableKeepAlive: true,
    keepAliveInitialDelay: 0
});

// Test database connection
const connectDB = async () => {
    try {
        const connection = await pool.getConnection();
        console.log('✅ MySQL Database Connected Successfully');
        console.log(`📊 Database: ${process.env.DB_NAME}`);
        connection.release();
        return true;
    } catch (error) {
        console.error('❌ MySQL Connection Error:', error.message);
        console.error('Please check:');
        console.error('1. MySQL is installed and running');
        console.error('2. Database credentials are correct in .env file');
        console.error('3. Database "pharmacy_system" exists');
        process.exit(1);
    }
};

const ensureDefaultAdmin = async () => {
    try {
        const [existing] = await pool.query(
            'SELECT id FROM users WHERE email = ? OR username = ?',
            ['admin@pharmacy.com', 'admin']
        );

        if (existing.length === 0) {
            const hashedPassword = await bcrypt.hash('Admin@123', 10);
            await pool.query(
                `INSERT INTO users (username, email, password_hash, full_name, role, is_active)
                 VALUES (?, ?, ?, ?, ?, ?)`,
                ['admin', 'admin@pharmacy.com', hashedPassword, 'System Administrator', 'admin', 1]
            );
            console.log('✅ Default admin user created: admin@pharmacy.com / Admin@123');
        }
    } catch (error) {
        console.error('Failed to ensure default admin user:', error);
    }
};

module.exports = { pool, connectDB, ensureDefaultAdmin };