const express = require('express');
const cors = require('cors');
const app = express();

app.use(cors());
app.use(express.json());

app.get('/api/test', (req, res) => {
    res.json({ success: true, message: 'Backend is working!' });
});

app.post('/api/auth/login', (req, res) => {
    const { email, password } = req.body;
    if (email === 'admin@pharmacy.com' && password === 'Admin@123') {
        res.json({
            success: true,
            token: 'test-token-123',
            user: {
                id: 1,
                username: 'admin',
                email: 'admin@pharmacy.com',
                full_name: 'System Administrator',
                role: 'admin'
            }
        });
    } else {
        res.status(401).json({ success: false, message: 'Invalid credentials' });
    }
});

app.listen(5000, () => {
    console.log('Test server running on port 5000');
});