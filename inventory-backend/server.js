const express = require('express');
const cors = require('cors');
require('dotenv').config();

const itemRoutes        = require('./routes/items');
const categoryRoutes    = require('./routes/categories');
const supplierRoutes    = require('./routes/suppliers');
const transactionRoutes = require('./routes/transactions');

const app = express();
app.use(cors());
app.use(express.json());

app.use('/api/items',        itemRoutes);
app.use('/api/categories',   categoryRoutes);
app.use('/api/suppliers',    supplierRoutes);
app.use('/api/transactions', transactionRoutes);

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`Server running on port ${PORT}`));
