import { describe, it, expect, beforeAll, afterAll } from '@jest/globals';
import request from 'supertest';
import app from '../src/server.js';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

describe('Experience Routes', () => {
  let authToken;
  let userId;
  let experienceId;

  beforeAll(async () => {
    // Limpar banco
    await prisma.skill.deleteMany({});
    await prisma.education.deleteMany({});
    await prisma.experience.deleteMany({});
    await prisma.profile.deleteMany({});
    await prisma.user.deleteMany({});

    // Criar usuário de teste
    const registerResponse = await request(app)
      .post('/api/auth/register')
      .send({
        email: 'exp-test@example.com',
        password: 'Test@123456',
        name: 'Experience Test User',
      });

    authToken = registerResponse.body.token;
    userId = registerResponse.body.user.id;
  });

  afterAll(async () => {
    await prisma.skill.deleteMany({});
    await prisma.education.deleteMany({});
    await prisma.experience.deleteMany({});
    await prisma.profile.deleteMany({});
    await prisma.user.deleteMany({});
    await prisma.$disconnect();
  });

  describe('POST /api/experiences', () => {
    it('should create a new experience', async () => {
      const response = await request(app)
        .post('/api/experiences')
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          company: 'Tech Company',
          position: 'Senior Developer',
          startDate: '2020-01-01',
          endDate: '2023-12-31',
          description: 'Worked on various projects',
          isCurrent: false,
        });

      expect(response.status).toBe(201);
      expect(response.body).toHaveProperty('id');
      expect(response.body.company).toBe('Tech Company');
      expect(response.body.position).toBe('Senior Developer');
      
      experienceId = response.body.id;
    });

    it('should create current experience without end date', async () => {
      const response = await request(app)
        .post('/api/experiences')
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          company: 'Current Company',
          position: 'Tech Lead',
          startDate: '2023-01-01',
          isCurrent: true,
        });

      expect(response.status).toBe(201);
      expect(response.body.isCurrent).toBe(true);
      expect(response.body.endDate).toBeNull();
    });

    it('should require authentication', async () => {
      const response = await request(app)
        .post('/api/experiences')
        .send({
          company: 'Tech Company',
          position: 'Developer',
          startDate: '2020-01-01',
        });

      expect(response.status).toBe(401);
    });

    it('should validate required fields', async () => {
      const response = await request(app)
        .post('/api/experiences')
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          company: 'Tech Company',
        });

      expect(response.status).toBe(400);
    });
  });

  describe('GET /api/experiences', () => {
    it('should get all user experiences', async () => {
      const response = await request(app)
        .get('/api/experiences')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
      expect(Array.isArray(response.body)).toBe(true);
      expect(response.body.length).toBeGreaterThan(0);
    });

    it('should require authentication', async () => {
      const response = await request(app)
        .get('/api/experiences');

      expect(response.status).toBe(401);
    });
  });

  describe('GET /api/experiences/:id', () => {
    it('should get experience by id', async () => {
      const response = await request(app)
        .get(`/api/experiences/${experienceId}`)
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
      expect(response.body.id).toBe(experienceId);
      expect(response.body.company).toBe('Tech Company');
    });

    it('should return 404 for non-existent experience', async () => {
      const response = await request(app)
        .get('/api/experiences/non-existent-id')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(404);
    });
  });

  describe('PUT /api/experiences/:id', () => {
    it('should update experience', async () => {
      const response = await request(app)
        .put(`/api/experiences/${experienceId}`)
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          company: 'Updated Tech Company',
          position: 'Lead Developer',
        });

      expect(response.status).toBe(200);
      expect(response.body.company).toBe('Updated Tech Company');
      expect(response.body.position).toBe('Lead Developer');
    });

    it('should not update other user experience', async () => {
      // Criar outro usuário
      const otherUser = await request(app)
        .post('/api/auth/register')
        .send({
          email: 'other@example.com',
          password: 'Test@123456',
          name: 'Other User',
        });

      const response = await request(app)
        .put(`/api/experiences/${experienceId}`)
        .set('Authorization', `Bearer ${otherUser.body.token}`)
        .send({
          company: 'Hacked Company',
        });

      expect(response.status).toBe(403);
    });
  });

  describe('DELETE /api/experiences/:id', () => {
    it('should delete experience', async () => {
      const response = await request(app)
        .delete(`/api/experiences/${experienceId}`)
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);

      // Verificar se foi realmente deletado
      const getResponse = await request(app)
        .get(`/api/experiences/${experienceId}`)
        .set('Authorization', `Bearer ${authToken}`);

      expect(getResponse.status).toBe(404);
    });

    it('should return 404 when deleting non-existent experience', async () => {
      const response = await request(app)
        .delete('/api/experiences/non-existent-id')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(404);
    });
  });
});
