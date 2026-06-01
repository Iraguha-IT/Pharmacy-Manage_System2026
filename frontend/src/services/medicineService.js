import api from './api';

export const medicineService = {
  getAll: async (params = {}) => {
    const response = await api.get('/medicines', { params });
    return response.data;
  },
  
  getById: async (id) => {
    const response = await api.get(`/medicines/${id}`);
    return response.data;
  },
  
  create: async (medicineData) => {
    const response = await api.post('/medicines', medicineData);
    return response.data;
  },
  
  update: async (id, medicineData) => {
    const response = await api.put(`/medicines/${id}`, medicineData);
    return response.data;
  },
  
  delete: async (id) => {
    const response = await api.delete(`/medicines/${id}`);
    return response.data;
  },
  
  getLowStock: async () => {
    const response = await api.get('/medicines/alerts/low-stock');
    return response.data;
  },
  
  getExpiringSoon: async () => {
    const response = await api.get('/medicines/alerts/expiring-soon');
    return response.data;
  },
};