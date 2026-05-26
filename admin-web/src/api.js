import axios from 'axios';

const api = axios.create({
  baseURL: '/api',
});

// Items
export const getItems       = (params) => api.get('/items', { params });
export const getItem        = (id)     => api.get(`/items/${id}`);
export const createItem     = (data)   => api.post('/items', data);
export const updateItem     = (id, data) => api.put(`/items/${id}`, data);
export const deleteItem     = (id)     => api.delete(`/items/${id}`);
export const getLowStock    = ()       => api.get('/items/alerts/low-stock');

// Categories
export const getCategories  = ()       => api.get('/categories');
export const createCategory = (data)   => api.post('/categories', data);
export const updateCategory = (id, data) => api.put(`/categories/${id}`, data);
export const deleteCategory = (id)     => api.delete(`/categories/${id}`);

// Suppliers
export const getSuppliers   = ()       => api.get('/suppliers');
export const createSupplier = (data)   => api.post('/suppliers', data);
export const updateSupplier = (id, data) => api.put(`/suppliers/${id}`, data);
export const deleteSupplier = (id)     => api.delete(`/suppliers/${id}`);

// Transactions
export const getTransactions  = (params) => api.get('/transactions', { params });
export const createTransaction = (data)  => api.post('/transactions', data);
