const express = require('express');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3003;

app.use(helmet());
app.use(express.json({ limit: '10mb' }));

const limiter = rateLimit({ windowMs: 15 * 60 * 1000, max: 100 });
app.use(limiter);

app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    service: 'product-service',
    timestamp: new Date().toISOString(),
    version: process.env.APP_VERSION || '1.0.0',
  });
});

app.get('/ready', (req, res) => res.status(200).json({ status: 'ready' }));

app.get('/api/products', (req, res) => {
  const { page = 1, limit = 10, category } = req.query;
  res.json({ products: [], total: 0, page: Number(page), limit: Number(limit) });
});

app.get('/api/products/:id', (req, res) => {
  const { id } = req.params;
  res.json({ id, name: 'Sample Product', price: 99.99, stock: 100, category: 'general' });
});

app.post('/api/products', (req, res) => {
  const { name, price, stock, category } = req.body;
  if (!name || price === undefined) {
    return res.status(400).json({ error: 'name and price are required' });
  }
  res.status(201).json({ id: Date.now().toString(), name, price, stock: stock || 0, category });
});

app.put('/api/products/:id', (req, res) => {
  const { id } = req.params;
  res.json({ id, ...req.body });
});

app.delete('/api/products/:id', (req, res) => {
  res.status(204).send();
});

app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Internal Server Error' });
});

const server = app.listen(PORT, () => {
  console.log(`Product service running on port ${PORT}`);
});

process.on('SIGTERM', () => {
  server.close(() => process.exit(0));
});

module.exports = app;
