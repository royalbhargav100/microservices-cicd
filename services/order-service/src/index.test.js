const request = require('supertest');
const app = require('./index');

describe('Order Service - Unit Tests', () => {
  let server;

  beforeAll((done) => {
    server = app.listen(0, done);
  });

  afterAll((done) => {
    server.close(done);
  });

  // ── Health Check ──────────────────────────────────────
  describe('GET /health', () => {
    it('should return 200 with healthy status', async () => {
      const res = await request(app).get('/health');
      expect(res.status).toBe(200);
      expect(res.body.status).toBe('healthy');
      expect(res.body.service).toBe('order-service');
    });
  });

  describe('GET /ready', () => {
    it('should return 200 with ready status', async () => {
      const res = await request(app).get('/ready');
      expect(res.status).toBe(200);
      expect(res.body.status).toBe('ready');
    });
  });

  // ── GET /api/orders ───────────────────────────────────
  describe('GET /api/orders', () => {
    it('should return orders list', async () => {
      const res = await request(app).get('/api/orders');
      expect(res.status).toBe(200);
      expect(res.body).toHaveProperty('orders');
      expect(Array.isArray(res.body.orders)).toBe(true);
    });
  });

  // ── GET /api/orders/:id ───────────────────────────────
  describe('GET /api/orders/:id', () => {
    it('should return an order by ID', async () => {
      const res = await request(app).get('/api/orders/order-123');
      expect(res.status).toBe(200);
      expect(res.body).toHaveProperty('id');
      expect(res.body).toHaveProperty('status');
    });
  });

  // ── POST /api/orders ──────────────────────────────────
  describe('POST /api/orders', () => {
    it('should create a new order', async () => {
      const res = await request(app)
        .post('/api/orders')
        .send({ userId: 'user-1', items: [{ productId: 'p1', qty: 2 }] });
      expect(res.status).toBe(201);
      expect(res.body).toHaveProperty('id');
      expect(res.body.status).toBe('created');
    });

    it('should return 400 when userId is missing', async () => {
      const res = await request(app)
        .post('/api/orders')
        .send({ items: [{ productId: 'p1', qty: 1 }] });
      expect(res.status).toBe(400);
    });

    it('should return 400 when items is empty', async () => {
      const res = await request(app)
        .post('/api/orders')
        .send({ userId: 'user-1', items: [] });
      expect(res.status).toBe(400);
    });
  });

  // ── PATCH /api/orders/:id/status ─────────────────────
  describe('PATCH /api/orders/:id/status', () => {
    it('should update order status', async () => {
      const res = await request(app)
        .patch('/api/orders/order-123/status')
        .send({ status: 'processing' });
      expect(res.status).toBe(200);
      expect(res.body.status).toBe('processing');
    });

    it('should reject invalid status', async () => {
      const res = await request(app)
        .patch('/api/orders/order-123/status')
        .send({ status: 'invalid-status' });
      expect(res.status).toBe(400);
    });
  });
});
