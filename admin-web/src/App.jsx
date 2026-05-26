import { Routes, Route, Navigate } from 'react-router-dom';
import Layout from './components/Layout';
import Dashboard from './pages/Dashboard';
import Items from './pages/Items';
import Categories from './pages/Categories';
import Suppliers from './pages/Suppliers';
import Transactions from './pages/Transactions';

export default function App() {
  return (
    <Routes>
      <Route path="/" element={<Layout />}>
        <Route index element={<Navigate to="/dashboard" replace />} />
        <Route path="dashboard"    element={<Dashboard />} />
        <Route path="items"        element={<Items />} />
        <Route path="categories"   element={<Categories />} />
        <Route path="suppliers"    element={<Suppliers />} />
        <Route path="transactions" element={<Transactions />} />
      </Route>
    </Routes>
  );
}
