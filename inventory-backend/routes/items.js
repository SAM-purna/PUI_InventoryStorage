const router = require('express').Router();
const pool   = require('../db');

// GET all items (with optional search/filter)
router.get('/', async (req, res) => {
  try {
    const { search, category_id, supplier_id, expiry_status } = req.query;
    let query = `
      SELECT i.*, c.name AS category_name, s.name AS supplier_name
      FROM items i
      LEFT JOIN categories c ON i.category_id = c.id
      LEFT JOIN suppliers  s ON i.supplier_id  = s.id
      WHERE 1=1
    `;
    const params = [];

    if (search) {
      query += ' AND i.name LIKE ?';
      params.push(`%${search}%`);
    }
    if (category_id) {
      query += ' AND i.category_id = ?';
      params.push(category_id);
    }
    if (supplier_id) {
      query += ' AND i.supplier_id = ?';
      params.push(supplier_id);
    }
    if (expiry_status === 'expired') {
      query += ' AND i.expiry_date < CURDATE()';
    } else if (expiry_status === 'expiring_soon') {
      query += ' AND i.expiry_date BETWEEN CURDATE() AND DATE_ADD(CURDATE(), INTERVAL 7 DAY)';
    } else if (expiry_status === 'ok') {
      query += ' AND i.expiry_date > DATE_ADD(CURDATE(), INTERVAL 7 DAY)';
    }

    query += ' ORDER BY i.expiry_date ASC';
    const [rows] = await pool.query(query, params);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET low stock alerts
router.get('/alerts/low-stock', async (req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT * FROM items WHERE stock <= min_stock ORDER BY stock ASC'
    );
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET single item
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT i.*, c.name AS category_name, s.name AS supplier_name
       FROM items i
       LEFT JOIN categories c ON i.category_id = c.id
       LEFT JOIN suppliers  s ON i.supplier_id  = s.id
       WHERE i.id = ?`,
      [req.params.id]
    );
    if (!rows.length) return res.status(404).json({ error: 'Item not found' });
    res.json(rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST create item
router.post('/', async (req, res) => {
  try {
    const { name, sku, category_id, supplier_id, stock, min_stock, price, expiry_date, unit } = req.body;
    const [result] = await pool.query(
      `INSERT INTO items (name, sku, category_id, supplier_id, stock, min_stock, price, expiry_date, unit)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [name, sku, category_id, supplier_id, stock, min_stock, price, expiry_date, unit]
    );
    res.status(201).json({ id: result.insertId, message: 'Item created' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// PUT update item
router.put('/:id', async (req, res) => {
  try {
    const { name, sku, category_id, supplier_id, stock, min_stock, price, expiry_date, unit } = req.body;
    await pool.query(
      `UPDATE items
       SET name=?, sku=?, category_id=?, supplier_id=?, stock=?, min_stock=?, price=?, expiry_date=?, unit=?
       WHERE id=?`,
      [name, sku, category_id, supplier_id, stock, min_stock, price, expiry_date, unit, req.params.id]
    );
    res.json({ message: 'Item updated' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// DELETE item
router.delete('/:id', async (req, res) => {
  try {
    await pool.query('DELETE FROM items WHERE id = ?', [req.params.id]);
    res.json({ message: 'Item deleted' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;
