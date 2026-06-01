const express = require('express');
const router = express.Router();
const { getStats, getSalesChart } = require('../controllers/dashboardController');
const { authenticateToken } = require('../middleware/auth');

router.get('/stats', authenticateToken, getStats);
router.get('/sales-chart', authenticateToken, getSalesChart);

module.exports = router;