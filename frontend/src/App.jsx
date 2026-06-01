import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';

// Pages
import Login from './pages/Login';
import Register from './pages/Register';
import Dashboard from './pages/Dashboard';
import MedicineList from './pages/Medicines/MedicineList';
import AddMedicine from './pages/Medicines/AddMedicine';
import EditMedicine from './pages/EditMedicine';
import POS from './pages/Sales/POS';
import SalesHistory from './pages/Sales/SalesHistory';
import SupplierList from './pages/Suppliers/SupplierList';
import CustomerList from './pages/Customers/CustomerList';
import SalesReport from './pages/Reports/SalesReport';
import StockReport from './pages/Reports/StockReport';
import Profile from './pages/Settings/Profile';

// Components
import PrivateRoute from './components/PrivateRoute';
import Layout from './components/Layout/Layout';

function App() {
  return (
    <Router future={{ v7_startTransition: true, v7_relativeSplatPath: true }}>
      <Routes>
        <Route path="/login" element={<Login />} />
        <Route path="/register" element={<Register />} />
        <Route element={<PrivateRoute />}>
          <Route element={<Layout />}>
            <Route path="/" element={<Navigate to="/dashboard" />} />
            <Route path="/dashboard" element={<Dashboard />} />
            <Route path="/medicines" element={<MedicineList />} />
            <Route path="/medicines/add" element={<AddMedicine />} />
            <Route path="/medicines/edit/:id" element={<EditMedicine />} />
            <Route path="/pos" element={<POS />} />
            <Route path="/sales" element={<SalesHistory />} />
            <Route path="/suppliers" element={<SupplierList />} />
            <Route path="/customers" element={<CustomerList />} />
            <Route path="/reports/sales" element={<SalesReport />} />
            <Route path="/reports/stock" element={<StockReport />} />
            <Route path="/profile" element={<Profile />} />
          </Route>
        </Route>
      </Routes>
    </Router>
  );
}

export default App;