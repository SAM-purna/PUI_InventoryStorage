import { Link } from 'react-router-dom';

const features = [
  {
    title: 'Stock Management',
    desc: 'Easily add, edit, and delete items. Track stock levels in real time and get notified when items run low.',
  },
  {
    title: 'Expiry Tracking',
    desc: 'Monitor product expiry dates with color-coded alerts. Never sell expired products again.',
  },
  {
    title: 'Sales & Restock Logs',
    desc: 'Record every sale and restock transaction. View full history to understand your inventory flow.',
  },
  {
    title: 'Smart Search & Filter',
    desc: 'Find products instantly by name, category, supplier, or expiry status with powerful filtering.',
  },
  {
    title: 'Supplier Management',
    desc: 'Keep track of all your suppliers with contact info. Link products directly to their source.',
  },
  {
    title: 'Mobile App Ready',
    desc: 'Access your inventory on the go with our Flutter mobile app for Android and iOS.',
  },
];

const steps = [
  {
    step: '01',
    title: 'Add Your Products',
    desc: 'Set up your inventory by adding products with details like SKU, category, supplier, price, and expiry date.',
  },
  {
    step: '02',
    title: 'Track Stock Daily',
    desc: 'Log sales and restocks to keep your stock levels accurate. The system updates automatically.',
  },
  {
    step: '03',
    title: 'Get Smart Alerts',
    desc: 'Receive instant alerts when stock is low or products are nearing expiry so you can act fast.',
  },
];

export default function Landing() {
  return (
    <div className="bg-gray-50">

      {/* Hero Section */}
      <section className="bg-white">
        <div className="max-w-6xl mx-auto px-6 py-24 flex flex-col items-center text-center gap-6">
          <span className="bg-blue-50 text-blue-600 text-sm font-medium px-4 py-1.5 rounded-full">
            🎉 Now available on Android 
          </span>
          <h1 className="text-5xl font-extrabold text-gray-900 leading-tight max-w-3xl">
            Manage Your Mini Market <span className="text-blue-600">Inventory</span> with Ease
          </h1>
          <p className="text-lg text-gray-500 max-w-xl">
            A complete inventory management system built for mini markets. Track stock, monitor expiry dates, manage suppliers, and never run out of products again.
          </p>
          <div className="flex gap-4 mt-2">
            <a
              href="#download"
              className="bg-blue-600 text-white px-6 py-3 rounded-xl font-semibold hover:bg-blue-700 transition-colors"
            >
              Download App
            </a>
            <Link
              to="/catalog"
              className="bg-gray-100 text-gray-700 px-6 py-3 rounded-xl font-semibold hover:bg-gray-200 transition-colors"
            >
              View Catalog
            </Link>
          </div>

          {/* Hero Stats */}
          <div className="grid grid-cols-3 gap-12 mt-12 pt-12 border-t border-gray-100 w-full max-w-lg">
            {[
              { value: '100%', label: 'Real-time Stock' },
              { value: '24/7',  label: 'Always Available' },
              { value: 'Free',  label: 'Open to Use' },
            ].map(({ value, label }) => (
              <div key={label} className="text-center">
                <p className="text-3xl font-bold text-blue-600">{value}</p>
                <p className="text-sm text-gray-400 mt-1">{label}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Features Section */}
      <section id="features" className="py-24">
        <div className="max-w-6xl mx-auto px-6">
          <div className="text-center mb-14">
            <h2 className="text-3xl font-bold text-gray-800">Everything You Need</h2>
            <p className="text-gray-400 mt-3 max-w-xl mx-auto">
              Powerful features designed specifically for mini market owners and staff.
            </p>
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
            {features.map(({ title, desc }) => (
              <div key={title} className="bg-white rounded-2xl border border-gray-200 p-6 hover:shadow-md transition-shadow">
                <h3 className="font-semibold text-gray-800 mb-2">{title}</h3>
                <p className="text-sm text-gray-500 leading-relaxed">{desc}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* How It Works Section */}
      <section id="how-it-works" className="bg-white py-24">
        <div className="max-w-6xl mx-auto px-6">
          <div className="text-center mb-14">
            <h2 className="text-3xl font-bold text-gray-800">How It Works</h2>
            <p className="text-gray-400 mt-3 max-w-xl mx-auto">
              Get your inventory under control in just 3 simple steps.
            </p>
          </div>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
            {steps.map(({ step, title, desc }, i) => (
              <div key={step} className="flex flex-col items-center text-center relative">
                {/* Connector line */}
                {i < steps.length - 1 && (
                  <div className="hidden md:block absolute top-8 left-[60%] w-full h-0.5 bg-blue-100 z-0" />
                )}
                <div className="w-16 h-16 rounded-2xl bg-blue-600 text-white text-xl font-bold flex items-center justify-center mb-5 z-10">
                  {step}
                </div>
                <h3 className="font-semibold text-gray-800 mb-2">{title}</h3>
                <p className="text-sm text-gray-500 leading-relaxed">{desc}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Download Section */}
      <section id="download" className="py-24 bg-blue-600">
        <div className="max-w-6xl mx-auto px-6 text-center">
          <h2 className="text-3xl font-bold text-white mb-4">Download the Mobile App</h2>
          <p className="text-blue-100 mb-10 max-w-lg mx-auto">
            Manage your inventory anywhere, anytime. Available on Android and iOS.
          </p>
          <div className="flex justify-center gap-4 flex-wrap">
            <a
              href="#"
              className="flex items-center gap-3 bg-white text-gray-800 px-6 py-3 rounded-xl font-semibold hover:bg-gray-100 transition-colors"
            >
              <div className="text-left">
                <p className="text-xs text-gray-400">Get it on</p>
                <p className="font-bold">Google Play</p>
              </div>
            </a>
            <a
              href="#"
              className="flex items-center gap-3 bg-white text-gray-800 px-6 py-3 rounded-xl font-semibold hover:bg-gray-100 transition-colors"
            >
              <div className="text-left">
                <p className="text-xs text-gray-400">Download on the</p>
                <p className="font-bold">App Store</p>
              </div>
            </a>
          </div>
        </div>
      </section>

      {/* Contact Section */}
      <section id="contact" className="py-24 bg-white">
        <div className="max-w-6xl mx-auto px-6">
          <div className="text-center mb-14">
            <h2 className="text-3xl font-bold text-gray-800">Contact Us</h2>
            <p className="text-gray-400 mt-3">Have questions? We're here to help.</p>
          </div>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-6 max-w-3xl mx-auto">
            {[
              { label: 'Store', value: 'MiniMarket Sejahtera' },
              { label: 'Email', value: 'admin@minimarket.com' },
              { label: 'Phone', value: '+62 812 3456 7890' },
            ].map(({ label, value }) => (
              <div key={label} className="bg-gray-50 rounded-2xl border border-gray-200 p-6 text-center">
                <p className="text-xs text-gray-400 mb-1">{label}</p>
                <p className="font-semibold text-gray-800">{value}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="bg-gray-900 text-gray-400 py-8">
        <div className="max-w-6xl mx-auto px-6 flex flex-col md:flex-row justify-between items-center gap-4">
          <div className="flex items-center gap-2">
            <span className="text-white font-semibold">MiniMarket Inventory</span>
          </div>
          <p className="text-sm">© {new Date().getFullYear()} MiniMarket. All rights reserved.</p>
          <div className="flex gap-6 text-sm">
            <a href="#features"     className="hover:text-white transition-colors">Features</a>
            <a href="#how-it-works" className="hover:text-white transition-colors">How It Works</a>
            <a href="#contact"      className="hover:text-white transition-colors">Contact</a>
          </div>
        </div>
      </footer>
    </div>
  );
}
