import { Link, useLocation } from 'react-router-dom';

export default function Navbar() {
  const { pathname } = useLocation();

  return (
    <nav className="bg-white border-b border-gray-200 sticky top-0 z-50">
      <div className="max-w-6xl mx-auto px-6 py-4 flex items-center justify-between">
        {/* Logo */}
        <Link to="/" className="flex items-center gap-2">
          <div>
            <h1 className="text-lg font-bold text-gray-800 leading-none">MiniMarket</h1>
            <p className="text-xs text-gray-400">Inventory System</p>
          </div>
        </Link>

        {/* Nav Links */}
        <div className="flex items-center gap-6">
          <Link
            to="/"
            className={`text-sm font-medium transition-colors ${
              pathname === '/' ? 'text-blue-600' : 'text-gray-500 hover:text-gray-800'
            }`}
          >
            Home
          </Link>
          <Link
            to="/catalog"
            className={`text-sm font-medium transition-colors ${
              pathname === '/catalog' ? 'text-blue-600' : 'text-gray-500 hover:text-gray-800'
            }`}
          >
            Product Catalog
          </Link>
          <a
            href="http://localhost:5173"
            target="_blank"
            rel="noreferrer"
            className="text-sm font-medium bg-blue-600 text-white px-4 py-2 rounded-lg hover:bg-blue-700 transition-colors"
          >
            Admin Login
          </a>
        </div>
      </div>
    </nav>
  );
}
