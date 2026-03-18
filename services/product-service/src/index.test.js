const request = require('supertest');
const app = require('./index');

describe('Product Service - Unit Tests', () => {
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
      expect(res.body.service).toBe('product-service');
    });
  });

  describe('GET /ready', () => {
    it('should return 200 with ready status', async () => {
      const res = await request(app).get('/ready');
      expect(res.status).toBe(200);
      expect(res.body.status).toBe('ready');
    });
  });

  // ── GET /api/products ─────────────────────────────────
  describe('GET /api/products', () => {
    it('should return product list with pagination', async () => {
      const res = await request(app).get('/api/products');
      expect(res.status).toBe(200);
      expect(res.body).toHaveProperty('products');
      expect(res.body).toHaveProperty('total');
      expect(res.body).toHaveProperty('page');
      expect(res.body).toHaveProperty('limit');
    });

    it('should accept page and limit query params', async () => {
      const res = await request(app).get('/api/products?page=2&limit=5');
      expect(res.status).toBe(200);
      expect(res.body.page).toBe(2);
      expect(res.body.limit).toBe(5);
    });
  });

  // ── GET /api/products/:id ─────────────────────────────
  describe('GET /api/products/:id', () => {
    it('should return a product by ID', async () => {
      const res = await request(app).get('/api/products/prod-123');
      expect(res.status).toBe(200);
      expect(res.body).toHaveProperty('id');
      expect(res.body).toHaveProperty('name');
      expect(res.body).toHaveProperty('price');
    });
  });

  // ── POST /api/products ────────────────────────────────
  describe('POST /api/products', () => {
    it('should create a new product', async () => {
      const res = await request(app)
        .post('/api/products')
        .send({ name: 'Test Product', price: 29.99, stock: 50, category: 'electronics' });
      expect(res.status).toBe(201);
      expect(res.body).toHaveProperty('id');
      expect(res.body.name).toBe('Test Product');
      expect(res.body.price).toBe(29.99);
    });

    it('should return 400 when name is missing', async () => {
      const res = await request(app)
        .post('/api/products')
        .send({ price: 19.99 });
      expect(res.status).toBe(400);
    });

    it('should return 400 when price is missing', async () => {
      const res = await request(app)
        .post('/api/products')
        .send({ name: 'No Price Product' });
      expect(res.status).toBe(400);
    });
  });

  // ── PUT /api/products/:id ─────────────────────────────
  describe('PUT /api/products/:id', () => {
    it('should update a product', async () => {
      const res = await request(app)
        .put('/api/products/prod-123')
        .send({ name: 'Updated Product', price: 39.99 });
      expect(res.status).toBe(200);
      expect(res.body.name).toBe('Updated Product');
    });
  });

  // ── DELETE /api/products/:id ──────────────────────────
  describe('DELETE /api/products/:id', () => {
    it('should delete a product and return 204', async () => {
      const res = await request(app).delete('/api/products/prod-123');
      expect(res.status).toBe(204);
    });
  });
});
