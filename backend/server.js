const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const helmet = require('helmet');
const dotenv = require('dotenv');
const { connectDB, ensureDefaultAdmin } = require('./src/config/db');

// Load environment variables
dotenv.config();

const app = express();

// Middleware
app.use(helmet()); // Security headers
app.use(cors()); // Enable CORS for frontend
app.use(express.json()); // Parse JSON bodies
app.use(express.urlencoded({ extended: true })); // Parse URL-encoded bodies
app.use(morgan('dev')); // Logging

// Test route
app.get('/api/test', (req, res) => {
    res.json({ 
        success: true, 
        message: 'Pharmacy API is working!',
        timestamp: new Date().toISOString()
    });
});

// Import routes (we'll create these next)
app.use('/api/auth', require('./src/routes/authRoutes'));
app.use('/api/medicines', require('./src/routes/medicineRoutes'));
app.use('/api/sales', require('./src/routes/saleRoutes'));
app.use('/api/suppliers', require('./src/routes/supplierRoutes'));
app.use('/api/dashboard', require('./src/routes/dashboardRoutes'));

// 404 handler for undefined routes
app.use((req, res) => {
    res.status(404).json({ 
        success: false, 
        message: `Route ${req.originalUrl} not found` 
    });
});

// Global error handler
app.use((err, req, res, next) => {
    console.error('Error:', err.stack);
    res.status(500).json({ 
        success: false, 
        message: 'Something went wrong!',
        error: process.env.NODE_ENV === 'development' ? err.message : {}
    });
});

// Start server
const PORT = process.env.PORT || 5000;

const startServer = async () => {
    try {
        // Connect to database
        await connectDB();
        await ensureDefaultAdmin();
        
        // Start listening
        app.listen(PORT, () => {
            console.log(`🚀 Server is running!`);
            console.log(`📍 URL: http://localhost:${PORT}`);
            console.log(`🧪 Test API: http://localhost:${PORT}/api/test`);
            console.log(`📝 Environment: ${process.env.NODE_ENV}`);
        });
    } catch (error) {
        console.error('Failed to start server:', error);
    }
};

startServer();