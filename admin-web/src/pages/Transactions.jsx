import { useEffect, useState } from 'react';
import { getTransactions, getItems, createTransaction } from '../api';

const EMPTY = { item_id: '', type: 'sale', quantity: '', note: '' };

export default function Transactions() {
  const [transactions, setTxns] = useState([]);
  const [items, setItems]       = useState([]);
  const [filter, setFilter]     = useState('');
  const [modal, setModal]       = useState(false);
  const [form, setForm]         = useState(EMPTY);
  const [loading, setLoading]   = useState(false);

  const fetchTxns = () => getTransactions(filter ? { type: filter } : {}).then(r => setTxns(r.data));
  useEffect(() => { fetchTxns(); getItems().then(r => setItems(r.data)); }, []);
  useEffect(() => { fetchTxns(); }, [filter]);

  const handleSubmit = async () => {
    setLoading(true);
    try {
      await createTransaction({ ...form, quantity: Number(form.quantity) });
      setModal(false);
      fetchTxns();
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="p-8">
      <div className="flex justify-between items-center mb-6">
        <h2 className="text-2xl font-bold text-gray-800">Transactions</h2>
        <button onClick={() => { setForm(EMPTY); setModal(true); }} className="bg-blue-600 text-white px-4 py-2 rounded-lg text-sm hover:bg-blue-700">
          + Log Transaction
        </button>
      </div>

      {/* Filter */}
      <div className="flex gap-2 mb-6">
        {['', 'sale', 'restock'].map(t => (
          <button
            key={t}
            onClick={() => setFilter(t)}
            className={`px-4 py-1.5 rounded-full text-sm font-medium border transition-colors ${
              filter === t ? 'bg-blue-600 text-white border-blue-600' : 'bg-white text-gray-600 border-gray-200 hover:bg-gray-50'
            }`}
          >
            {t === '' ? 'All' : t.charAt(0).toUpperCase() + t.slice(1)}
          </button>
        ))}
      </div>

      <div className="bg-white rounded-xl border border-gray-200 overflow-hidden">
        <table className="w-full text-sm">
          <thead className="text-gray-400 border-b border-gray-100">
            <tr>
              {['#', 'Item', 'Type', 'Qty', 'Note', 'Date'].map(h => (
                <th key={h} className="text-left px-4 py-3 font-medium">{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {transactions.map((t, i) => (
              <tr key={t.id} className="border-b border-gray-50 hover:bg-gray-50">
                <td className="px-4 py-3 text-gray-400">{i + 1}</td>
                <td className="px-4 py-3 font-medium">{t.item_name}</td>
                <td className="px-4 py-3">
                  <span className={`px-2 py-0.5 rounded-full text-xs font-medium ${
                    t.type === 'sale' ? 'bg-red-50 text-red-600' : 'bg-green-50 text-green-600'
                  }`}>
                    {t.type}
                  </span>
                </td>
                <td className="px-4 py-3">{t.quantity}</td>
                <td className="px-4 py-3 text-gray-400">{t.note || '—'}</td>
                <td className="px-4 py-3 text-gray-400">{new Date(t.created_at).toLocaleString('id-ID')}</td>
              </tr>
            ))}
            {transactions.length === 0 && (
              <tr><td colSpan={6} className="text-center py-8 text-gray-400">No transactions yet.</td></tr>
            )}
          </tbody>
        </table>
      </div>

      {modal && (
        <div className="fixed inset-0 bg-black/30 flex items-center justify-center z-50">
          <div className="bg-white rounded-2xl p-6 w-full max-w-sm shadow-xl">
            <h3 className="text-lg font-bold mb-4">Log Transaction</h3>
            <div className="flex flex-col gap-3">
              <div>
                <label className="text-xs text-gray-500 mb-1 block">Item</label>
                <select className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm" value={form.item_id} onChange={e => setForm(f => ({ ...f, item_id: e.target.value }))}>
                  <option value="">Select item...</option>
                  {items.map(i => <option key={i.id} value={i.id}>{i.name}</option>)}
                </select>
              </div>
              <div>
                <label className="text-xs text-gray-500 mb-1 block">Type</label>
                <select className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm" value={form.type} onChange={e => setForm(f => ({ ...f, type: e.target.value }))}>
                  <option value="sale">Sale</option>
                  <option value="restock">Restock</option>
                </select>
              </div>
              <div>
                <label className="text-xs text-gray-500 mb-1 block">Quantity</label>
                <input type="number" className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm" value={form.quantity} onChange={e => setForm(f => ({ ...f, quantity: e.target.value }))} />
              </div>
              <div>
                <label className="text-xs text-gray-500 mb-1 block">Note (optional)</label>
                <input type="text" className="w-full border border-gray-200 rounded-lg px-3 py-2 text-sm" value={form.note} onChange={e => setForm(f => ({ ...f, note: e.target.value }))} />
              </div>
            </div>
            <div className="flex justify-end gap-2 mt-4">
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
