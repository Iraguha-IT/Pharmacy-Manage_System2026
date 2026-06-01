const express = require('express');
const router = express.Router();
const { authenticateToken } = require('../middleware/auth');

// Temporary placeholder routes
router.get('/', authenticateToken, (req, res) => {
    res.json({ success: true, message: 'Supplier routes - Coming soon' });
});

module.exports = router;