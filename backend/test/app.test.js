import assert from 'node:assert/strict';
import test from 'node:test';
import request from 'supertest';
import { app } from '../src/app.js';

test('hello endpoint returns the API envelope without a database', async () => {
  const response = await request(app).get('/api/v1/hello');

  assert.equal(response.status, 200);
  assert.deepEqual(response.body, {
    success: true,
    data: {
      service: 'shivam-electricals-api',
      message: 'Hello from Shivam Electricals ERP.'
    }
  });
});

test('admin routes require authentication', async () => {
  const response = await request(app).get('/api/v1/stores/admin-ping');

  assert.equal(response.status, 401);
  assert.equal(response.body.success, false);
});

test('staff registration requires a name, contact, and valid password', async () => {
  const response = await request(app)
    .post('/api/v1/auth/register')
    .send({ name: 'New Staff', password: 'short' });

  assert.equal(response.status, 422);
  assert.equal(response.body.success, false);
});

test('staff approval requires authentication', async () => {
  const response = await request(app)
    .post('/api/v1/users/staff/507f1f77bcf86cd799439011/approve')
    .send({ storeId: '507f1f77bcf86cd799439012' });

  assert.equal(response.status, 401);
  assert.equal(response.body.success, false);
});

test('staff rejection requires authentication', async () => {
  const response = await request(app)
    .post('/api/v1/users/staff/507f1f77bcf86cd799439011/reject');

  assert.equal(response.status, 401);
  assert.equal(response.body.success, false);
});

test('login requires a non-empty body', async () => {
  const response = await request(app).post('/api/v1/auth/login').send({});

  assert.equal(response.status, 422);
});

test('product routes require authentication', async () => {
  const response = await request(app).post('/api/v1/products');

  assert.equal(response.status, 401);
  assert.equal(response.body.success, false);
  assert.deepEqual(response.body.errors, {});
});

test('dealer routes require authentication', async () => {
  const response = await request(app).post('/api/v1/dealers');

  assert.equal(response.status, 401);
  assert.equal(response.body.success, false);
  assert.deepEqual(response.body.errors, {});
});

test('unknown routes use the API error envelope', async () => {
  const response = await request(app).get('/api/v1/not-found');

  assert.equal(response.status, 404);
  assert.deepEqual(response.body, {
    success: false,
    message: 'Route not found.',
    errors: {}
  });
});
