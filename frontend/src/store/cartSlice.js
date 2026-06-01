import { createSlice } from '@reduxjs/toolkit';

const initialState = {
  items: [],
  totalAmount: 0,
  discount: 0,
  tax: 0,
  finalAmount: 0,
};

const cartSlice = createSlice({
  name: 'cart',
  initialState,
  reducers: {
    addToCart: (state, action) => {
      const existingItem = state.items.find(item => item.id === action.payload.id);
      
      if (existingItem) {
        existingItem.quantity += action.payload.quantity || 1;
        existingItem.totalPrice = existingItem.quantity * existingItem.selling_price;
      } else {
        state.items.push({
          ...action.payload,
          quantity: action.payload.quantity || 1,
          totalPrice: (action.payload.quantity || 1) * action.payload.selling_price,
        });
      }
      
      // Recalculate totals
      state.totalAmount = state.items.reduce((sum, item) => sum + item.totalPrice, 0);
      state.finalAmount = state.totalAmount - state.discount + state.tax;
    },
    removeFromCart: (state, action) => {
      state.items = state.items.filter(item => item.id !== action.payload);
      state.totalAmount = state.items.reduce((sum, item) => sum + item.totalPrice, 0);
      state.finalAmount = state.totalAmount - state.discount + state.tax;
    },
    updateQuantity: (state, action) => {
      const { id, quantity } = action.payload;
      const item = state.items.find(item => item.id === id);
      if (item) {
        item.quantity = quantity;
        item.totalPrice = quantity * item.selling_price;
        state.totalAmount = state.items.reduce((sum, item) => sum + item.totalPrice, 0);
        state.finalAmount = state.totalAmount - state.discount + state.tax;
      }
    },
    clearCart: (state) => {
      state.items = [];
      state.totalAmount = 0;
      state.discount = 0;
      state.tax = 0;
      state.finalAmount = 0;
    },
    setDiscount: (state, action) => {
      state.discount = action.payload;
      state.finalAmount = state.totalAmount - state.discount + state.tax;
    },
    setTax: (state, action) => {
      state.tax = action.payload;
      state.finalAmount = state.totalAmount - state.discount + state.tax;
    },
  },
});

export const { addToCart, removeFromCart, updateQuantity, clearCart, setDiscount, setTax } = cartSlice.actions;
export default cartSlice.reducer;