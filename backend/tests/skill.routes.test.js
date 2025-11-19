import { describe, test, expect, beforeAll, afterAll } from '@jest/globals';
import request from 'supertest';
import app from '../src/server.js';
import prisma from '../src/config/database.js';

let authToken;
let userId;
let skillId;
let otherUserId;
let otherAuthToken;

beforeAll(async () => {
  // Limpar dados de teste
  await prisma.skillEndorsement.deleteMany({});
  await prisma.skill.deleteMany({});
  await prisma.user.deleteMany({ 
    where: { 
      email: { 
        in: ['test-skill@example.com', 'test-skill-other@example.com'] 
      } 
    } 
  });

  // Criar usuário de teste
  const registerResponse = await request(app)
    .post('/api/auth/register')
    .send({
      name: 'Test Skill User',
      email: 'test-skill@example.com',
      password: 'Test123!@#'
    });

  authToken = registerResponse.body.token;
  userId = registerResponse.body.user.id;

  // Criar outro usuário para testes de endorse
  const otherUserResponse = await request(app)
    .post('/api/auth/register')
    .send({
      name: 'Other Skill User',
      email: 'test-skill-other@example.com',
      password: 'Test123!@#'
    });

  otherAuthToken = otherUserResponse.body.token;
  otherUserId = otherUserResponse.body.user.id;
});

afterAll(async () => {
  // Limpar dados de teste
  await prisma.skillEndorsement.deleteMany({});
  await prisma.skill.deleteMany({ where: { userId } });
  await prisma.user.deleteMany({ where: { id: { in: [userId, otherUserId] } } });
  await prisma.$disconnect();
});

describe('Skill Routes', () => {
  describe('POST /api/skills', () => {
    test('should create skill successfully', async () => {
      const response = await request(app)
        .post('/api/skills')
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          name: 'React',
          category: 'Frontend',
          level: 'EXPERT'
        });

      expect(response.status).toBe(201);
      expect(response.body).toHaveProperty('id');
      expect(response.body.name).toBe('React');
      expect(response.body.category).toBe('Frontend');
      expect(response.body.level).toBe('EXPERT');
      skillId = response.body.id;
    });

    test('should create skill with default level', async () => {
      const response = await request(app)
        .post('/api/skills')
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          name: 'Node.js',
          category: 'Backend'
        });

      expect(response.status).toBe(201);
      expect(response.body.level).toBeDefined();
    });

    test('should require authentication', async () => {
      const response = await request(app)
        .post('/api/skills')
        .send({
          name: 'Python',
          category: 'Backend'
        });

      expect(response.status).toBe(401);
    });

    test('should validate required fields', async () => {
      const response = await request(app)
        .post('/api/skills')
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          category: 'Backend'
          // Missing name
        });

      expect(response.status).toBe(400);
    });
  });

  describe('GET /api/skills', () => {
    beforeAll(async () => {
      // Criar mais skills para testes de filtro
      await request(app)
        .post('/api/skills')
        .set('Authorization', `Bearer ${authToken}`)
        .send({ name: 'Vue.js', category: 'Frontend', level: 'INTERMEDIATE' });

      await request(app)
        .post('/api/skills')
        .set('Authorization', `Bearer ${authToken}`)
        .send({ name: 'PostgreSQL', category: 'Database', level: 'ADVANCED' });
    });

    test('should list all skills for authenticated user', async () => {
      const response = await request(app)
        .get('/api/skills')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
      expect(Array.isArray(response.body)).toBe(true);
      expect(response.body.length).toBeGreaterThanOrEqual(3);
    });

    test('should filter skills by category', async () => {
      const response = await request(app)
        .get('/api/skills?category=Frontend')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
      expect(Array.isArray(response.body)).toBe(true);
      response.body.forEach(skill => {
        expect(skill.category).toBe('Frontend');
      });
    });

    test('should filter skills by level', async () => {
      const response = await request(app)
        .get('/api/skills?level=EXPERT')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
      expect(Array.isArray(response.body)).toBe(true);
      response.body.forEach(skill => {
        expect(skill.level).toBe('EXPERT');
      });
    });

    test('should require authentication', async () => {
      const response = await request(app)
        .get('/api/skills');

      expect(response.status).toBe(401);
    });
  });

  describe('PUT /api/skills/:id', () => {
    test('should update skill', async () => {
      const response = await request(app)
        .put(`/api/skills/${skillId}`)
        .set('Authorization', `Bearer ${authToken}`)
        .send({
          level: 'ADVANCED',
          name: 'React.js'
        });

      expect(response.status).toBe(200);
      expect(response.body.level).toBe('ADVANCED');
      expect(response.body.name).toBe('React.js');
    });
  });

  describe('POST /api/skills/:id/endorse', () => {
    test('should endorse skill from another user', async () => {
      const response = await request(app)
        .post(`/api/skills/${skillId}/endorse`)
        .set('Authorization', `Bearer ${otherAuthToken}`);

      expect(response.status).toBe(200);
      expect(response.body).toHaveProperty('message');
    });

    test('should not endorse own skill', async () => {
      const response = await request(app)
        .post(`/api/skills/${skillId}/endorse`)
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(400);
      expect(response.body).toHaveProperty('error');
    });

    test('should not endorse same skill twice', async () => {
      const response = await request(app)
        .post(`/api/skills/${skillId}/endorse`)
        .set('Authorization', `Bearer ${otherAuthToken}`);

      expect(response.status).toBe(400);
    });

    test('should require authentication', async () => {
      const response = await request(app)
        .post(`/api/skills/${skillId}/endorse`);

      expect(response.status).toBe(401);
    });
  });

  describe('DELETE /api/skills/:id', () => {
    test('should delete skill', async () => {
      const response = await request(app)
        .delete(`/api/skills/${skillId}`)
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
    });

    test('should return 404 for non-existent skill', async () => {
      const response = await request(app)
        .delete('/api/skills/99999999')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(404);
    });
  });
});
