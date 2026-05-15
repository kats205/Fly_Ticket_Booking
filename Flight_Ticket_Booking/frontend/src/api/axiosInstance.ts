import axios from 'axios';

const axiosInstance = axios.create({
  baseURL: import.meta.env.VITE_API_BASE_URL || 'https://localhost:7198/api',
  timeout: 10000,
});

axiosInstance.interceptors.request.use(
  (config) => {
    // Add JWT logic here
    const token = localStorage.getItem('token');
    if (token && config.headers) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  (error) => {
    return Promise.reject(error);
  }
);

axiosInstance.interceptors.response.use(
  (response) => response,
  (error) => {
    // Handle global errors here (e.g. 401 Unauthorized)
    return Promise.reject(error);
  }
);

export default axiosInstance;
