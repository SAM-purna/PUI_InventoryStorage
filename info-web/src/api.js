import axios from 'axios';

const api = axios.create({ baseURL: '/api' });

export const getItems      = (params) => api.get('/items', { params });
export const getCategories = ()       => api.get('/categories');
export const getSuppliers  = ()       => api.get('/suppliers');
