import { useEffect, useState } from 'react';
import { getItems, getCategories, getSuppliers, createItem, updateItem, deleteItem } from '../api';

const EMPTY = { name: '', sku: '', category_id: '', supplier_id: '', stock: '', min_stock: 5, price: '', expiry_date: '', unit: '' };

export default function Items() {
  const [items, setItems]           = useState([]);
  const [categories, setCategories] = useState([]);
  const [suppliers, setSuppliers]   = useState([]);
  const [filters, setFilters]       = useState({ search: '', category_id: '', supplier_id: '', expiry_status: '' });
  const [modal, setModal]           = useState(false);
  const [form, setForm]             = useState(EMPTY);
  const [editId, setEditId]         = useState(null);
  const [loading, setLoading]       = useState(false);

  const fetchItems = () => getItems(filters).then(r => setItems(r.data));

  useEffect(() => {
    fetchItems();
    getCategories().then(r => setCategories(r.data));
    getSuppliers().then(r => setSuppliers(r.data));
  }, []);

  useEffect(() => { fetchItems(); }, [filters]);

  const openCreate = () => { setForm(EMPTY); setEditId(null); setModal(true); };
  const openEdit   = (item) => {
    setForm({ ...item, expiry_date: item.expiry_date?.split('T')[0] || '' });
    setEditId(item.id);
    setModal(true);
  };

  const handleSubmit = async () => {
    setLoading(true);
    try {
      if (editId) await updateItem(editId, form);
      else        await createItem(form);
      setModal(false);
      fetchItems();
    } finally {
      setLoading(false);
    }
  };

  const handleDelete = async (id) => {
    if (!confirm('Delete this item?')) return;
    await deleteItem(id);
    fetchItems();
  };

  const today = new Date().toISOString().split('T')[0];
  const expiryBadge = (date) => {
    if (!date) return null;
    const d = date.split('T')[0];
    const diff = (new Date(d) - new Date()) / 86400000;
    if (diff < 0)  return <span className="px-2 py-0.5 rounded-full text-xs bg-red-100 text-red-600">Expired</span>;
    if (diff <= 7) return <span className="px-2 py-0.5 rounded-full text-xs bg-orange-100 text-orange-600">Expiring Soon</span>;
    return <span className="px-2 py-0.5 rounded-full text-xs bg-green-100 text-green-600">OK</span>;
  };

  return (
    <div className="p-8">
      <div className="flex justify-between items-center mb-6">
        <h2 className="text-2xl font-bold text-gray-800">Items</h2>
        <button onClick={openCreate} className="bg-blue-600 text-white px-4 py-2 rounded-lg text-sm hover:bg-blue-700">
          + Add Item
        </button>
      </div>

      {/* Filters */}
      <div className="bg-white rounded-xl border border-gray-200 p-4 mb-6 flex flex-wrap gap-3">
        <input
          placeholder="Search name..."
          className="border border-gray-200 rounded-lg px-3 py-2 text-sm flex-1 min-w-[140px]"
          value={filters.search}
          onChange={e => setFilters(f => ({ ...f, search: e.target.value }))}
        />
        <select className="border border-gray-200 rounded-lg px-3 py-2 text-sm" value={filters.category_id} onChange={e => setFilters(f => ({ ...f, category_id: e.target.value }))}>
          <option value="">All Categories</option>
          {categories.map(c => <option key={c.id} value={c.id}>{c.name}</option>)}
        </select>
        <select className="border border-gray-200 rounded-lg px-3 py-2 text-sm" value={filters.supplier_id} onChange={e => setFilters(f => ({ ...f, supplier_id: e.target.value }))}>
          <option value="">All Suppliers</option>
          {suppliers.map(s => <option key={s.id} value={s.id}>{s.name}</option>)}
        </select>
        <select className="border border-gray-200 rounded-lg px-3 py-2 text-sm" value={filters.expiry_status} onChange={e => setFilters(f => ({ ...f, expiry_status: e.target.value }))}>
          <option value="">All Expiry</option>
          <option value="expired">Expired</option>
          <option value="expiring_soon">Expiring Soon</option>
          <option value="ok">OK</option>
        </select>
      </div>

      {/* Table */}
      <div className="bg-white rounded-xl border border-gray-200 overflow-x-auto">
        <table className="w-full text-sm">
          <thead className="text-gray-400 border-b border-gray-100">
            <tr>
              {['Name','SKU','Category','Supplier','Stock','Price','Expiry','Actions'].map(h => (
                <th key={h} className="text-left px-4 py-3 font-medium">{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {items.map(item => (
              <tr key={item.id} className="border-b border-gray-50 hover:bg-gray-50">
                <td className="px-4 py-3 font-medium">{item.name}</td>
                <td className="px-4 py-3 text-gray-400">{item.sku}</td>
                <td className="px-4 py-3">{item.category_name || '—'}</td>
                <td className="px-4 py-3">{item.supplier_name || '—'}</td>
                <td className="px-4 py-3">
                  <span className={item.stock <= item.min_stock ? 'text-red-500 font-semibold' : ''}>
                    {item.stock} {item.unit}
                  </span>
                </td>
                <td className="px-4 py-3">Rp {Number(item.price).toLocaleString('id-ID')}</td>
                <td className="px-4 py-3">{expiryBadge(item.expiry_date)}</td>
                <td className="px-4 py-3 flex gap-2">
                  <button onClick={() => openEdit(item)} className="text-blue-500 hover:underline">Edit</button>
                  <button onClick={() => handleDelete(item.id)} className="text-red-400 hover:underline">Delete</button>
                </td>
              </tr>
            ))}
            {items.length === 0 && (
              <tr><td colSpan={8} className="text-center py-8 text-gray-400">No items found.</td></tr>
            )}
          </tbody>
        </table>
      </div>

      {/* Modal */}
      {modal && (
        <div className="fixed inset-0 bg-black/30 flex items-center justify-center z-50">
          <div className="bg-white rounded-2xl p-6 w-full max-w-lg shadow-xl">
            <h3 className="text-lg font-bold mb-4">{editId ? 'Edit Item' : 'Add Item'}</h3>
            <div className="grid grid-cols-2 gap-3">
              {[
                { label: 'Name',       key: 'name',        type: 'text' },
                { label: 'SKU',        key: 'sku',         type: 'text' },
                { label: 'Stock',      key: 'stock',       type: 'number' },
                { label: 'Min Stock',  key: 'min_stock',   type: 'number' },
                { label: 'Price (Rp)', key: 'price',       type: 'number' },
                { label: 'Unit',       key: 'unit',        type: 'text' },
                { label: 'Expiry Date',key: 'expiry_date', type: 'date' },
              ].map(({ label, key, type }) => (
                <div key={key} className="flex flex-col gap-1">
                  <label className="text-xs text-gray-500">{label}</label>
                  <input
                    type={type}
                    className="border border-gray-200 rounded-lg px-3 py-2 text-sm"
                    value={form[key]}
                    onChange={e => setForm(f => ({ ...f, [key]: e.target.value }))}
                  />
                </div>
              ))}
              <div className="flex flex-col gap-1">
                <label className="text-xs text-gray-500">Category</label>
                <select className="border border-gray-200 rounded-lg px-3 py-2 text-sm" value={form.category_id} onChange={e => setForm(f => ({ ...f, category_id: e.target.value }))}>
                  <option value="">Select...</option>
                  {categories.map(c => <option key={c.id} value={c.id}>{c.name}</option>)}
                </select>
              </div>
              <div className="flex flex-col gap-1">
                <label className="text-xs text-gray-500">Supplier</label>
                <select className="border border-gray-200 rounded-lg px-3 py-2 text-sm" value={form.supplier_id} onChange={e => setForm(f => ({ ...f, supplier_id: e.target.value }))}>
                  <option value="">Select...</option>
                  {suppliers.map(s => <option key={s.id} value={s.id}>{s.name}</option>)}
                </select>
              </div>
            </div>
            <div className="flex justify-end gap-2 mt-6">
              <button onClick={() => setModal(false)} className="px-4 py-2 rounded-lg text-sm text-gray-500 hover:bg-gray-100">Cancel</button>
              <button onClick={handleSubmit} disabled={loading} className="px-4 py-2 rounded-lg text-sm bg-blue-600 text-white hover:bg-blue-700 disabled:opacity-50">
                {loading ? 'Saving...' : 'Save'}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
