const router = require('express').Router();
const pool   = require('../db');

// GET all transactions (filter by type and/or item_id)
router.get('/', async (req, res) => {
  try {
    const { type, item_id } = req.query;
    let query = `
      SELECT t.*, i.name AS item_name
      FROM transactions t
      LEFT JOIN items i ON t.item_id = i.id
      WHERE 1=1
    `;
    const params = [];

    if (type) {
      query += ' AND t.type = ?';
      params.push(type);
    }
    if (item_id) {
      query += ' AND t.item_id = ?';
      params.push(item_id);
    }

    query += ' ORDER BY t.created_at DESC';
    const [rows] = await pool.query(query, params);
    res.json(rows);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET single transaction
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT t.*, i.name AS item_name
       FROM transactions t
       LEFT JOIN items i ON t.item_id = i.id
       WHERE t.id = ?`,
      [req.params.id]
    );
    if (!rows.length) return res.status(404).json({ error: 'Transaction not found' });
    res.json(rows[0]);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// POST log a transaction (sale or restock)
// Atomically records the transaction and updates item stock
router.post('/', async (req, res) => {
  const conn = await pool.getConnection();
  try {
    const { item_id, type, quantity, note } = req.body;

    if (!['sale', 'restock'].includes(type)) {
      return res.status(400).json({ error: 'Type must be "sale" or "restock"' });
    }
    if (!quantity || quantity <= 0) {
      return res.status(400).json({ error: 'Quantity must be a positive number' });
    }

    await conn.beginTransaction();

    const [result] = await conn.query(
      'INSERT INTO transactions (item_id, type, quantity, note) VALUES (?, ?, ?, ?)',
      [item_id, type, quantity, note]
    );

    const stockChange = type === 'sale' ? -quantity : quantity;
    await conn.query(
      'UPDATE items SET stock = stock + ? WHERE id = ?',
      [stockChange, item_id]
    );

    await conn.commit();
    res.status(201).json({ id: result.insertId, message: 'Transaction recorded' });
  } catch (err) {
    await conn.rollback();
    res.status(500).json({ error: err.message });
  } finally {
    conn.release();
  }
});

module.exports = router;
