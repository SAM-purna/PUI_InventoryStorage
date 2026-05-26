import { useEffect, useState } from 'react';
import { getItems, getCategories, getSuppliers } from '../api';

export default function Catalog() {
  const [items, setItems]           = useState([]);
  const [categories, setCategories] = useState([]);
  const [suppliers, setSuppliers]   = useState([]);
  const [filters, setFilters]       = useState({ search: '', category_id: '', supplier_id: '', expiry_status: '' });
  const [loading, setLoading]       = useState(true);

  const fetchItems = () => {
    setLoading(true);
    getItems(filters)
      .then(r => setItems(r.data))
      .finally(() => setLoading(false));
  };

  useEffect(() => {
    getCategories().then(r => setCategories(r.data));
    getSuppliers().then(r => setSuppliers(r.data));
  }, []);

  useEffect(() => { fetchItems(); }, [filters]);

  const stockBadge = (item) => {
    if (item.stock === 0)             return <span className="px-2 py-0.5 rounded-full text-xs bg-red-100 text-red-600 font-medium">Out of Stock</span>;
    if (item.stock <= item.min_stock) return <span className="px-2 py-0.5 rounded-full text-xs bg-yellow-100 text-yellow-600 font-medium">Low Stock</span>;
    return <span className="px-2 py-0.5 rounded-full text-xs bg-green-100 text-green-600 font-medium">In Stock</span>;
  };

  const expiryBadge = (date) => {
    if (!date) return null;
    const diff = (new Date(date.split('T')[0]) - new Date()) / 86400000;
    if (diff < 0)  return <span className="px-2 py-0.5 rounded-full text-xs bg-red-100 text-red-500">Expired</span>;
    if (diff <= 7) return <span className="px-2 py-0.5 rounded-full text-xs bg-orange-100 text-orange-500">Exp. Soon</span>;
    return null;
  };

  return (
    <div className="min-h-screen bg-gray-50">
      {/* Page Header */}
      <div className="bg-white border-b border-gray-200">
        <div className="max-w-6xl mx-auto px-6 py-8">
          <h1 className="text-2xl font-bold text-gray-800">Product Catalog</h1>
          <p className="text-gray-400 text-sm mt-1">Browse all available products in our store.</p>
        </div>
      </div>

      <div className="max-w-6xl mx-auto px-6 py-8">
        {/* Search & Filters */}
        <div className="bg-white rounded-xl border border-gray-200 p-4 mb-8 flex flex-wrap gap-3">
          <input
            type="text"
            placeholder="🔍 Search products..."
            className="border border-gray-200 rounded-lg px-3 py-2 text-sm flex-1 min-w-[180px]"
            value={filters.search}
            onChange={e => setFilters(f => ({ ...f, search: e.target.value }))}
          />
          <select
            className="border border-gray-200 rounded-lg px-3 py-2 text-sm"
            value={filters.category_id}
            onChange={e => setFilters(f => ({ ...f, category_id: e.target.value }))}
          >
            <option value="">All Categories</option>
            {categories.map(c => <option key={c.id} value={c.id}>{c.name}</option>)}
          </select>
          <select
            className="border border-gray-200 rounded-lg px-3 py-2 text-sm"
            value={filters.supplier_id}
            onChange={e => setFilters(f => ({ ...f, supplier_id: e.target.value }))}
          >
            <option value="">All Suppliers</option>
            {suppliers.map(s => <option key={s.id} value={s.id}>{s.name}</option>)}
          </select>
          <select
            className="border border-gray-200 rounded-lg px-3 py-2 text-sm"
            value={filters.expiry_status}
            onChange={e => setFilters(f => ({ ...f, expiry_status: e.target.value }))}
          >
            <option value="">All Expiry</option>
            <option value="ok">Fresh</option>
            <option value="expiring_soon">Expiring Soon</option>
            <option value="expired">Expired</option>
          </select>
        </div>

        {/* Count */}
        <p className="text-sm text-gray-400 mb-4">{items.length} products found</p>

        {/* Product Grid */}
        {loading ? (
          <div className="text-center py-20 text-gray-400">Loading products...</div>
        ) : items.length === 0 ? (
          <div className="text-center py-20 text-gray-400">No products found.</div>
        ) : (
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4 gap-4">
            {items.map(item => (
              <div key={item.id} className="bg-white rounded-xl border border-gray-200 p-5 hover:shadow-md transition-shadow">
                <div className="flex justify-between items-start mb-3">
                  <span className="text-xs text-gray-400 bg-gray-100 px-2 py-0.5 rounded-full">
                    {item.category_name || 'Uncategorized'}
                  </span>
                  {expiryBadge(item.expiry_date)}
                </div>
                <h3 className="font-semibold text-gray-800 mb-1">{item.name}</h3>
                <p className="text-xs text-gray-400 mb-3">SKU: {item.sku || '—'}</p>
                <div className="text-lg font-bold text-blue-600 mb-3">
                  Rp {Number(item.price).toLocaleString('id-ID')}
                  <span className="text-xs text-gray-400 font-normal ml-1">/ {item.unit || 'pcs'}</span>
                </div>
                <div className="flex items-center justify-between">
                  {stockBadge(item)}
                  <span className="text-xs text-gray-400">{item.stock} {item.unit} left</span>
                </div>
                {item.supplier_name && (
                  <p className="text-xs text-gray-400 mt-3 pt-3 border-t border-gray-100">
                    🚚 {item.supplier_name}
                  </p>
                )}
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
