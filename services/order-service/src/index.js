const express = require('express');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3002;

app.use(helmet());
app.use(express.json({ limit: '10mb' }));

const limiter = rateLimit({ windowMs: 15 * 60 * 1000, max: 100 });
app.use(limiter);

app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    service: 'order-service',
    timestamp: new Date().toISOString(),
    version: process.env.APP_VERSION || '1.0.0',
  });
});

app.get('/ready', (req, res) => res.status(200).json({ status: 'ready' }));

app.get('/api/orders', (req, res) => {
  res.json({ orders: [], total: 0 });
});

app.get('/api/orders/:id', (req, res) => {
  const { id } = req.params;
  res.json({ id, userId: 'user-123', status: 'pending', items: [], total: 0 });
});

app.post('/api/orders', (req, res) => {
  const { userId, items } = req.body;
  if (!userId || !items || !items.length) {
    return res.status(400).json({ error: 'userId and items are required' });
  }
  res.status(201).json({ id: Date.now().toString(), userId, items, status: 'created' });
});

app.patch('/api/orders/:id/status', (req, res) => {
  const { id } = req.params;
  const { status } = req.body;
  const validStatuses = ['pending', 'processing', 'shipped', 'delivered', 'cancelled'];
  if (!validStatuses.includes(status)) {
    return res.status(400).json({ error: 'Invalid status' });
  }
  res.json({ id, status });
});

app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ error: 'Internal Server Error' });
});

const server = app.listen(PORT, () => {
  console.log(`Order service running on port ${PORT}`);
});

process.on('SIGTERM', () => {
  server.close(() => process.exit(0));
});

module.exports = app;
