const request = require('supertest');
const app = require('../src/index');

describe('User Service - Unit Tests', () => {
  let server;

  beforeAll((done) => {
    server = app.listen(0, done); // random port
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
      expect(res.body.service).toBe('user-service');
      expect(res.body.timestamp).toBeDefined();
      expect(res.body.version).toBeDefined();
    });
  });

  // ── Readiness Check ───────────────────────────────────
  describe('GET /ready', () => {
    it('should return 200 with ready status', async () => {
      const res = await request(app).get('/ready');
      expect(res.status).toBe(200);
      expect(res.body.status).toBe('ready');
    });
  });

  // ── List Users ────────────────────────────────────────
  describe('GET /api/users', () => {
    it('should return users list', async () => {
      const res = await request(app).get('/api/users');
      expect(res.status).toBe(200);
      expect(res.body).toHaveProperty('users');
      expect(res.body).toHaveProperty('total');
      expect(Array.isArray(res.body.users)).toBe(true);
    });
  });

  // ── Get User by ID ────────────────────────────────────
  describe('GET /api/users/:id', () => {
    it('should return a user by ID', async () => {
      const res = await request(app).get('/api/users/123');
      expect(res.status).toBe(200);
      expect(res.body).toHaveProperty('id', '123');
      expect(res.body).toHaveProperty('name');
      expect(res.body).toHaveProperty('email');
    });
  });

  // ── Create User ───────────────────────────────────────
  describe('POST /api/users', () => {
    it('should create a user with valid data', async () => {
      const res = await request(app)
        .post('/api/users')
        .send({ name: 'John Doe', email: 'john@example.com' });
      expect(res.status).toBe(201);
      expect(res.body).toHaveProperty('id');
      expect(res.body.name).toBe('John Doe');
      expect(res.body.email).toBe('john@example.com');
    });

    it('should return 400 when name is missing', async () => {
      const res = await request(app)
        .post('/api/users')
        .send({ email: 'john@example.com' });
      expect(res.status).toBe(400);
      expect(res.body).toHaveProperty('error');
    });

    it('should return 400 when email is missing', async () => {
      const res = await request(app)
        .post('/api/users')
        .send({ name: 'John' });
      expect(res.status).toBe(400);
      expect(res.body).toHaveProperty('error');
    });

    it('should return 400 when body is empty', async () => {
      const res = await request(app)
        .post('/api/users')
        .send({});
      expect(res.status).toBe(400);
    });
  });
});
