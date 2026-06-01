import React, { useState, useEffect } from 'react';
import { useDispatch, useSelector } from 'react-redux';
import {
  Box,
  Grid,
  Card,
  CardContent,
  TextField,
  Button,
  Typography,
  Table,
  TableBody,
  TableCell,
  TableContainer,
  TableHead,
  TableRow,
  IconButton,
  Dialog,
  DialogTitle,
  DialogContent,
  DialogActions,
  Chip,
  Autocomplete,
  CircularProgress,
} from '@mui/material';
import {
  Add as AddIcon,
  Remove as RemoveIcon,
  Delete as DeleteIcon,
  ShoppingCart as CartIcon,
  Receipt as ReceiptIcon,
} from '@mui/icons-material';
import { addToCart, removeFromCart, updateQuantity, clearCart } from '../../store/cartSlice';
import api from '../../services/api';
import { toast } from 'react-toastify';

const POS = () => {
  const dispatch = useDispatch();
  const { items, totalAmount, discount, finalAmount } = useSelector((state) => state.cart);
  const [searchTerm, setSearchTerm] = useState('');
  const [medicines, setMedicines] = useState([]);
  const [customerInfo, setCustomerInfo] = useState({
    name: '',
    phone: '',
  });
  const [paymentMethod, setPaymentMethod] = useState('cash');
  const [openPayment, setOpenPayment] = useState(false);
  const [amountPaid, setAmountPaid] = useState(0);
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    searchMedicines();
  }, [searchTerm]);

  const searchMedicines = async () => {
    if (!searchTerm) {
      setMedicines([]);
      return;
    }
    try {
      const response = await api.get('/medicines', {
        params: { search: searchTerm, limit: 10 },
      });
      setMedicines(response.data.data);
    } catch (error) {
      console.error('Error searching medicines:', error);
    }
  };

  const handleAddToCart = (medicine) => {
    if (medicine.quantity <= 0) {
      toast.error('Medicine out of stock');
      return;
    }
    dispatch(addToCart(medicine));
    toast.success(`${medicine.name} added to cart`);
    setSearchTerm('');
  };

  const handleUpdateQuantity = (id, quantity) => {
    if (quantity < 1) {
      dispatch(removeFromCart(id));
    } else {
      dispatch(updateQuantity({ id, quantity }));
    }
  };

  const handleCheckout = async () => {
    if (items.length === 0) {
      toast.error('Cart is empty');
      return;
    }

    setOpenPayment(true);
  };

  const processSale = async () => {
    setLoading(true);
    try {
      const saleData = {
        items: items.map(item => ({
          medicine_id: item.id,
          quantity: item.quantity,
          unit_price: item.selling_price,
        })),
        customer_name: customerInfo.name,
        customer_phone: customerInfo.phone,
        payment_method: paymentMethod,
        subtotal: totalAmount,
        discount_amount: discount,
        total_amount: finalAmount,
      };

      const response = await api.post('/sales', saleData);
      
      if (response.data.success) {
        toast.success('Sale completed successfully!');
        dispatch(clearCart());
        setCustomerInfo({ name: '', phone: '' });
        setOpenPayment(false);
        
        // Print receipt
        window.open(`/sales/${response.data.data.id}/invoice`, '_blank');
      }
    } catch (error) {
      toast.error(error.response?.data?.message || 'Sale failed');
    } finally {
      setLoading(false);
    }
  };

  const change = amountPaid - finalAmount;

  return (
    <Box>
      <Typography variant="h4" gutterBottom fontWeight="bold">
        Point of Sale
      </Typography>

      <Grid container spacing={3}>
        {/* Left Side - Product Search & Cart */}
        <Grid item xs={12} md={7}>
          <Card sx={{ mb: 3 }}>
            <CardContent>
              <Autocomplete
                freeSolo
                options={medicines}
                getOptionLabel={(option) => `${option.name} - ${option.medicine_code}`}
                onInputChange={(event, newValue) => setSearchTerm(newValue)}
                onChange={(event, newValue) => newValue && handleAddToCart(newValue)}
                renderInput={(params) => (
                  <TextField
                    {...params}
                    label="Search Medicine by Name or Code"
                    variant="outlined"
                    fullWidth
                    helperText="Type to search medicines"
                  />
                )}
              />
            </CardContent>
          </Card>

          <Card>
            <CardContent>
              <Typography variant="h6" gutterBottom>
                Shopping Cart
              </Typography>
              
              {items.length === 0 ? (
                <Box textAlign="center" py={4}>
                  <CartIcon sx={{ fontSize: 60, color: 'text.secondary' }} />
                  <Typography color="text.secondary">Cart is empty</Typography>
                </Box>
              ) : (
                <>
                  <TableContainer>
                    <Table>
                      <TableHead>
                        <TableRow>
                          <TableCell>Medicine</TableCell>
                          <TableCell align="center">Price</TableCell>
                          <TableCell align="center">Quantity</TableCell>
                          <TableCell align="right">Total</TableCell>
                          <TableCell align="center">Action</TableCell>
                        </TableRow>
                      </TableHead>
                      <TableBody>
                        {items.map((item) => (
                          <TableRow key={item.id}>
                            <TableCell>
                              <Typography variant="body2" fontWeight="bold">
                                {item.name}
                              </Typography>
                              <Typography variant="caption" color="text.secondary">
                                {item.medicine_code}
                              </Typography>
                            </TableCell>
                            <TableCell align="center">
                              RWF {item.selling_price.toLocaleString()}
                            </TableCell>
                            <TableCell align="center">
                              <Box display="flex" alignItems="center" justifyContent="center">
                                <IconButton
                                  size="small"
                                  onClick={() => handleUpdateQuantity(item.id, item.quantity - 1)}
                                >
                                  <RemoveIcon />
                                </IconButton>
                                <Typography sx={{ mx: 2 }}>{item.quantity}</Typography>
                                <IconButton
                                  size="small"
                                  onClick={() => handleUpdateQuantity(item.id, item.quantity + 1)}
                                >
                                  <AddIcon />
                                </IconButton>
                              </Box>
                            </TableCell>
                            <TableCell align="right">
                              RWF {item.totalPrice.toLocaleString()}
                            </TableCell>
                            <TableCell align="center">
                              <IconButton
                                color="error"
                                size="small"
                                onClick={() => dispatch(removeFromCart(item.id))}
                              >
                                <DeleteIcon />
                              </IconButton>
                            </TableCell>
                          </TableRow>
                        ))}
                      </TableBody>
                    </Table>
                  </TableContainer>

                  <Box mt={3}>
                    <Grid container spacing={2}>
                      <Grid item xs={6}>
                        <TextField
                          fullWidth
                          label="Customer Name"
                          value={customerInfo.name}
                          onChange={(e) => setCustomerInfo({ ...customerInfo, name: e.target.value })}
                        />
                      </Grid>
                      <Grid item xs={6}>
                        <TextField
                          fullWidth
                          label="Customer Phone"
                          value={customerInfo.phone}
                          onChange={(e) => setCustomerInfo({ ...customerInfo, phone: e.target.value })}
                        />
                      </Grid>
                    </Grid>

                    <Box mt={2} p={2} bgcolor="#f5f5f5" borderRadius={1}>
                      <Grid container spacing={2}>
                        <Grid item xs={6}>
                          <Typography variant="subtitle1">Subtotal:</Typography>
                          <Typography variant="h6">RWF {totalAmount.toLocaleString()}</Typography>
                        </Grid>
                        <Grid item xs={6}>
                          <Typography variant="subtitle1">Total:</Typography>
                          <Typography variant="h6" color="primary" fontWeight="bold">
                            RWF {finalAmount.toLocaleString()}
                          </Typography>
                        </Grid>
                      </Grid>
                    </Box>

                    <Button
                      fullWidth
                      variant="contained"
                      size="large"
                      onClick={handleCheckout}
                      sx={{ mt: 2 }}
                      startIcon={<ReceiptIcon />}
                    >
                      Checkout
                    </Button>
                  </Box>
                </>
              )}
            </CardContent>
          </Card>
        </Grid>

        {/* Right Side - Cart Summary */}
        <Grid item xs={12} md={5}>
          <Card>
            <CardContent>
              <Typography variant="h6" gutterBottom>
                Recent Sales
              </Typography>
              {/* Add recent sales list here */}
              <Typography color="text.secondary" textAlign="center" py={2}>
                Recent sales will appear here
              </Typography>
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Payment Dialog */}
      <Dialog open={openPayment} onClose={() => setOpenPayment(false)} maxWidth="sm" fullWidth>
        <DialogTitle>Complete Payment</DialogTitle>
        <DialogContent>
          <Box py={2}>
            <Typography variant="h6" gutterBottom>
              Total Amount: RWF {finalAmount.toLocaleString()}
            </Typography>
            
            <TextField
              fullWidth
              label="Amount Paid"
              type="number"
              value={amountPaid}
              onChange={(e) => setAmountPaid(parseFloat(e.target.value) || 0)}
              margin="normal"
            />
            
            {amountPaid >= finalAmount && (
              <Typography variant="h6" color="success.main" gutterBottom>
                Change: RWF {change.toLocaleString()}
              </Typography>
            )}

            <Box mt={2}>
              <Typography variant="subtitle2" gutterBottom>
                Payment Method
              </Typography>
              <Grid container spacing={1}>
                {['cash', 'card', 'mobile_money'].map((method) => (
                  <Grid item key={method}>
                    <Chip
                      label={method.replace('_', ' ').toUpperCase()}
                      onClick={() => setPaymentMethod(method)}
                      color={paymentMethod === method ? 'primary' : 'default'}
                      variant={paymentMethod === method ? 'filled' : 'outlined'}
                    />
                  </Grid>
                ))}
              </Grid>
            </Box>
          </Box>
        </DialogContent>
        <DialogActions>
          <Button onClick={() => setOpenPayment(false)}>Cancel</Button>
          <Button
            onClick={processSale}
            variant="contained"
            disabled={amountPaid < finalAmount || loading}
          >
            {loading ? <CircularProgress size={24} /> : 'Complete Sale'}
          </Button>
        </DialogActions>
      </Dialog>
    </Box>
  );
};

export default POS;