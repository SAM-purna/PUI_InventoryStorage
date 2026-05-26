import { useEffect, useState } from 'react';
import { getItems, getLowStock, getTransactions } from '../api';
import { BarChart, Bar, XAxis, YAxis, Tooltip, ResponsiveContainer } from 'recharts';

export default function Dashboard() {
  const [items, setItems]         = useState([]);
  const [lowStock, setLowStock]   = useState([]);
  const [transactions, setTxns]   = useState([]);
  const [loading, setLoading]     = useState(true);

  useEffect(() => {
    Promise.all([getItems(), getLowStock(), getTransactions()])
      .then(([i, l, t]) => {
        setItems(i.data);
        setLowStock(l.data);
        setTxns(t.data);
      })
      .finally(() => setLoading(false));
  }, []);

  const today = new Date().toISOString().split('T')[0];
  const expired     = items.filter(i => i.expiry_date && i.expiry_date < today);
  const expiringSoon = items.filter(i => {
    if (!i.expiry_date) return false;
    const diff = (new Date(i.expiry_date) - new Date()) / 86400000;
    return diff >= 0 && diff <= 7;
  });

  const recentTxns = transactions.slice(0, 5);

  const chartData = items.slice(0, 8).map(i => ({
    name: i.name.length > 10 ? i.name.slice(0, 10) + '…' : i.name,
    stock: i.stock,
    min: i.min_stock,
  }));

  if (loading) return <div className="p-8 text-gray-400">Loading...</div>;

  return (
    <div className="p-8">
      <h2 className="text-2xl font-bold text-gray-800 mb-6">Dashboard</h2>

      {/* Stat Cards */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4 mb-8">
        <StatCard label="Total Items"     value={items.length}       color="blue" />
        <StatCard label="Low Stock"       value={lowStock.length}    color="yellow" />
        <StatCard label="Expired"         value={expired.length}     color="red" />
        <StatCard label="Expiring Soon"   value={expiringSoon.length} color="orange" />
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
        {/* Stock Chart */}
        <div className="bg-white rounded-xl border border-gray-200 p-6">
          <h3 className="font-semibold text-gray-700 mb-4">Stock Overview (Top 8 Items)</h3>
          <ResponsiveContainer width="100%" height={220}>
            <BarChart data={chartData}>
              <XAxis dataKey="name" tick={{ fontSize: 11 }} />
              <YAxis tick={{ fontSize: 11 }} />
              <Tooltip />
              <Bar dataKey="stock" fill="#3b82f6" radius={[4, 4, 0, 0]} name="Stock" />
              <Bar dataKey="min"   fill="#fca5a5" radius={[4, 4, 0, 0]} name="Min Stock" />
            </BarChart>
          </ResponsiveContainer>
        </div>

        {/* Low Stock Alerts */}
        <div className="bg-white rounded-xl border border-gray-200 p-6">
          <h3 className="font-semibold text-gray-700 mb-4">⚠️ Low Stock Alerts</h3>
          {lowStock.length === 0 ? (
            <p className="text-sm text-gray-400">All items are well stocked.</p>
          ) : (
            <ul className="divide-y divide-gray-100">
              {lowStock.map(item => (
                <li key={item.id} className="flex justify-between py-2 text-sm">
                  <span className="text-gray-700">{item.name}</span>
                  <span className="text-red-500 font-medium">{item.stock} {item.unit}</span>
                </li>
              ))}
            </ul>
          )}
        </div>
      </div>

      {/* Recent Transactions */}
      <div className="bg-white rounded-xl border border-gray-200 p-6">
        <h3 className="font-semibold text-gray-700 mb-4">Recent Transactions</h3>
        <table className="w-full text-sm">
          <thead>
            <tr className="text-left text-gray-400 border-b border-gray-100">
              <th className="pb-2">Item</th>
              <th className="pb-2">Type</th>
              <th className="pb-2">Qty</th>
              <th className="pb-2">Date</th>
            </tr>
          </thead>
          <tbody>
            {recentTxns.map(t => (
              <tr key={t.id} className="border-b border-gray-50">
                <td className="py-2">{t.item_name}</td>
                <td className="py-2">
                  <span className={`px-2 py-0.5 rounded-full text-xs font-medium ${
                    t.type === 'sale' ? 'bg-red-50 text-red-600' : 'bg-green-50 text-green-600'
                  }`}>
                    {t.type}
                  </span>
                </td>
                <td className="py-2">{t.quantity}</td>
                <td className="py-2 text-gray-400">{new Date(t.created_at).toLocaleDateString()}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

function StatCard({ label, value, color }) {
  const colors = {
    blue:   'bg-blue-50 text-blue-700',
    yellow: 'bg-yellow-50 text-yellow-700',
    red:    'bg-red-50 text-red-700',
    orange: 'bg-orange-50 text-orange-700',
  };
  return (
    <div className={`rounded-xl p-5 ${colors[color]}`}>
      <p className="text-3xl font-bold">{value}</p>
      <p className="text-sm mt-1 opacity-80">{label}</p>
    </div>
  );
}
