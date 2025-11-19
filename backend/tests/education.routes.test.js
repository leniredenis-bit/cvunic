import { describe, test, expect, beforeAll, afterAll } from '@jest/globals';
import request from 'supertest';
import app from '../src/server.js';
import prisma from '../src/config/database.js';

let authToken;
let userId;
let educationId;

beforeAll(async () => {
  // Limpar dados de teste
  await prisma.education.deleteMany({});
  await prisma.user.deleteMany({ where: { email: 'test-education@example.com' } });

  // Criar usuário de teste
  const registerResponse = await request(app)
    .post('/api/auth/register')
    .send({
      name: 'Test Education User',
      email: 'test-education@example.com',
      password: 'Test123!@#'
    });

  authToken = registerResponse.body.token;
  userId = registerResponse.body.user.id;
});

afterAll(async () => {
  // Limpar dados de teste
  await prisma.education.deleteMany({ where: { userId } });
  await prisma.user.deleteMany({ where: { id: userId } });
  await prisma.$disconnect();
});

describe('Education Routes', () => {
  describe('POST /api/education', () => {
    test('should create education successfully', async () => {
      const response = await request(app)
        .post('/api/education')
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          institution: 'Universidade de São Paulo',
          studyType: 'Bacharelado',
          area: 'Ciência da Computação',
          startDate: '2018-03-01',
          endDate: '2022-12-15',
          grade: '9.5',
          isCurrent: false
        });

      expect(response.status).toBe(201);
      expect(response.body).toHaveProperty('id');
      expect(response.body.institution).toBe('Universidade de São Paulo');
      expect(response.body.area).toBe('Ciência da Computação');
      educationId = response.body.id;
    });

    test('should create current education without end date', async () => {
      const response = await request(app)
        .post('/api/education')
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          institution: 'MIT',
          studyType: 'Mestrado',
          area: 'Inteligência Artificial',
          startDate: '2023-01-15',
          isCurrent: true
        });

      expect(response.status).toBe(201);
      expect(response.body.isCurrent).toBe(true);
      expect(response.body.endDate).toBeNull();
    });

    test('should require authentication', async () => {
      const response = await request(app)
        .post('/api/education')
        .send({
          institution: 'Test University',
          studyType: 'Bacharelado',
          area: 'Test Area',
          startDate: '2020-01-01'
        });

      expect(response.status).toBe(401);
    });

    test('should validate required fields', async () => {
      const response = await request(app)
        .post('/api/education')
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          institution: 'Test University'
          // Missing required fields
        });

      expect(response.status).toBe(400);
    });
  });

  describe('GET /api/education', () => {
    test('should list all education records for authenticated user', async () => {
      const response = await request(app)
        .get('/api/education')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
      expect(Array.isArray(response.body)).toBe(true);
      expect(response.body.length).toBeGreaterThan(0);
    });

    test('should require authentication', async () => {
      const response = await request(app)
        .get('/api/education');

      expect(response.status).toBe(401);
    });
  });

  describe('GET /api/education/:id', () => {
    test('should get education by id', async () => {
      const response = await request(app)
        .get(`/api/education/${educationId}`)
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
      expect(response.body.id).toBe(educationId);
      expect(response.body.institution).toBe('Universidade de São Paulo');
    });

    test('should return 404 for non-existent education', async () => {
      const response = await request(app)
        .get('/api/education/99999999')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(404);
    });
  });

  describe('PUT /api/education/:id', () => {
    test('should update education', async () => {
      const response = await request(app)
        .put(`/api/education/${educationId}`)
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          grade: '10.0',
          institution: 'USP - Universidade de São Paulo'
        });

      expect(response.status).toBe(200);
      expect(response.body.grade).toBe('10.0');
      expect(response.body.institution).toBe('USP - Universidade de São Paulo');
    });

    test('should not update education from another user', async () => {
      // Criar outro usuário
      const otherUserResponse = await request(app)
        .post('/api/auth/register')
        .send({
          name: 'Other User',
          email: 'other-education@example.com',
          password: 'Test123!@#'
        });

      const otherToken = otherUserResponse.body.token;

      const response = await request(app)
        .put(`/api/education/${educationId}`)
        .set('Authorization', `Bearer ${otherToken}`)
        .send({
          grade: '5.0'
        });

      expect(response.status).toBe(403);

      // Limpar usuário de teste
      await prisma.user.deleteMany({ where: { email: 'other-education@example.com' } });
    });
  });

  describe('DELETE /api/education/:id', () => {
    test('should delete education', async () => {
      const response = await request(app)
        .delete(`/api/education/${educationId}`)
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
    });

    test('should confirm deletion', async () => {
      const response = await request(app)
        .get(`/api/education/${educationId}`)
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(404);
    });

    test('should return 404 when deleting non-existent education', async () => {
      const response = await request(app)
        .delete('/api/education/99999999')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(404);
    });
  });
});
