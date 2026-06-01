import React, { useState, useEffect } from 'react';
import {
  Box,
  Paper,
  Typography,
  Grid,
  Card,
  CardContent,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  Chip,
  TextField,
  InputAdornment,
  Button
} from '@mui/material';
import {
  Search as SearchIcon,
  Warning as WarningIcon,
  Download as DownloadIcon
} from '@mui/icons-material';
import api from '../../services/api';
import { toast } from 'react-toastify';

const StockReport = () => {
  const [medicines, setMedicines] = useState([]);
  const [searchTerm, setSearchTerm] = useState('');
  const [stats, setStats] = useState({
    totalItems: 0,
    totalValue: 0,
    lowStockItems: 0,
    expiringItems: 0
  });

  useEffect(() => {
    fetchMedicines();
    fetchStats();
  }, [searchTerm]);

  const fetchMedicines = async () => {
    try {
      const response = await api.get('/medicines', {
        params: { search: searchTerm, limit: 100 }
      });
      setMedicines(response.data.data || []);
    } catch (error) {
      toast.error('Failed to load stock data');
    }
  };

  const fetchStats = async () => {
    try {
      const response = await api.get('/dashboard/stats');
      setStats({
        totalItems: response.data.data.totalMedicines,
        totalValue: 15000000, // This should come from API
        lowStockItems: response.data.data.lowStock,
        expiringItems: 12 // This should come from API
      });
    } catch (error) {
      console.error('Failed to load stats');
    }
  };

  const getStockStatus = (quantity, reorderLevel) => {
    if (quantity === 0) {
      return <Chip label="Out of Stock" color="error" size="small" />;
    } else if (quantity <= reorderLevel) {
      return <Chip label="Low Stock" color="warning" size="small" />;
    } else {
      return <Chip label="In Stock" color="success" size="small" />;
    }
  };

  const getExpiryStatus = (expiryDate) => {
    const today = new Date();
    const expiry = new Date(expiryDate);
    const daysUntilExpiry = Math.ceil((expiry - today) / (1000 * 60 * 60 * 24));
    
    if (daysUntilExpiry < 0) {
      return <Chip label="Expired" color="error" size="small" />;
    } else if (daysUntilExpiry <= 30) {
      return <Chip label={`Expiring in ${daysUntilExpiry} days`} color="warning" size="small" />;
    } else {
      return <Chip label="Valid" color="success" size="small" />;
    }
  };

  return (
    <Box>
      <Typography variant="h4" gutterBottom fontWeight="bold">
        Stock Report
      </Typography>

      <Grid container spacing={3} sx={{ mb: 3 }}>
        <Grid item xs={12} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Total Medicines
              </Typography>
              <Typography variant="h4">
                {stats.totalItems}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} md={3}>
          <Card>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Total Stock Value
              </Typography>
              <Typography variant="h4">
                RWF {stats.totalValue.toLocaleString()}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} md={3}>
          <Card sx={{ bgcolor: '#fff3e0' }}>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Low Stock Alert
              </Typography>
              <Typography variant="h4" color="warning.main">
                {stats.lowStockItems}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
        <Grid item xs={12} md={3}>
          <Card sx={{ bgcolor: '#ffebee' }}>
            <CardContent>
              <Typography color="textSecondary" gutterBottom>
                Expiring Soon (30 days)
              </Typography>
              <Typography variant="h4" color="error.main">
                {stats.expiringItems}
              </Typography>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      <Paper sx={{ mb: 2, p: 2 }}>
        <Grid container spacing={2}>
          <Grid item xs={12} md={8}>
            <TextField
              fullWidth
              variant="outlined"
              placeholder="Search by name, code, or category..."
              value={searchTerm}
              onChange={(e) => setSearchTerm(e.target.value)}
              InputProps={{
                startAdornment: (
                  <InputAdornment position="start">
                    <SearchIcon />
                  </InputAdornment>
                ),
              }}
            />
          </Grid>
          <Grid item xs={12} md={4}>
            <Button
              fullWidth
              variant="contained"
              startIcon={<DownloadIcon />}
            >
              Export Stock Report
            </Button>
          </Grid>
        </Grid>
      </Paper>

      <TableContainer component={Paper}>
        <Table>
          <TableHead>
            <TableRow>
              <TableCell>Code</TableCell>
              <TableCell>Medicine Name</TableCell>
              <TableCell>Category</TableCell>
              <TableCell align="right">Current Stock</TableCell>
              <TableCell align="right">Reorder Level</TableCell>
              <TableCell align="right">Unit Price</TableCell>
              <TableCell align="right">Total Value</TableCell>
              <TableCell>Expiry Date</TableCell>
              <TableCell>Status</TableCell>
            </TableRow>
          </TableHead>
          <TableBody>
            {medicines.map((medicine) => (
              <TableRow key={medicine.id}>
                <TableCell>{medicine.medicine_code}</TableCell>
                <TableCell>
                  <Typography variant="body2" fontWeight="bold">
                    {medicine.name}
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    {medicine.generic_name}
                  </Typography>
                </TableCell>
                <TableCell>{medicine.category}</TableCell>
                <TableCell align="right">
                  <Box display="flex" alignItems="center" justifyContent="flex-end">
                    {medicine.quantity}
                    {medicine.quantity <= medicine.reorder_level && (
                      <WarningIcon color="warning" sx={{ ml: 1, fontSize: 16 }} />
                    )}
                  </Box>
                </TableCell>
                <TableCell align="right">{medicine.reorder_level}</TableCell>
                <TableCell align="right">
                  RWF {medicine.unit_price?.toLocaleString()}
                </TableCell>
                <TableCell align="right">
                  RWF {((medicine.quantity || 0) * (medicine.unit_price || 0)).toLocaleString()}
                </TableCell>
                <TableCell>
                  {getExpiryStatus(medicine.expiry_date)}
                  <Typography variant="caption" display="block">
                    {new Date(medicine.expiry_date).toLocaleDateString()}
                  </Typography>
                </TableCell>
                <TableCell>
                  {getStockStatus(medicine.quantity, medicine.reorder_level)}
                </TableCell>
              </TableRow>
            ))}
          </TableBody>
        </Table>
      </TableContainer>
    </Box>
  );
};

export default StockReport;