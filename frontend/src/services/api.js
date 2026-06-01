import axios from 'axios';

const API_URL = 'http://localhost:5000/api';

const api = axios.create({
  baseURL: API_URL,
  headers: {
    'Content-Type': 'application/json',
  },
  timeout: 30000,
});

// Add request interceptor
api.interceptors.request.use(
  (config) => {
    const token = localStorage.getItem('token');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    console.log(`Making ${config.method.toUpperCase()} request to: ${config.url}`);
    return config;
  },
  (error) => {
    console.error('Request Error:', error);
    return Promise.reject(error);
  }
);

// Add response interceptor
api.interceptors.response.use(
  (response) => {
    console.log(`Response received: ${response.status}`);
    return response;
  },
  (error) => {
    console.error('Response Error:', error.message);
    
    if (error.code === 'ERR_NETWORK') {
      console.error('Cannot connect to backend. Make sure it is running on port 5000');
      alert('Cannot connect to server. Please make sure backend is running.');
    }
    
    if (!error.response) {
      console.error('No response from server');
    }
    
    return Promise.reject(error);
  }
);

export default api;