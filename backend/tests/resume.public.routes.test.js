import { describe, test, expect, beforeAll, afterAll } from '@jest/globals';
import request from 'supertest';
import app from '../src/server.js';
import prisma from '../src/config/database.js';

let authToken;
let userId;
let userSlug;

beforeAll(async () => {
  // Limpar dados de teste
  await prisma.skillEndorsement.deleteMany({});
  await prisma.skill.deleteMany({});
  await prisma.education.deleteMany({});
  await prisma.experience.deleteMany({});
  await prisma.user.deleteMany({ where: { email: 'test-resume@example.com' } });

  // Criar usuário de teste
  const registerResponse = await request(app)
    .post('/api/auth/register')
    .send({
      name: 'Test Resume User',
      email: 'test-resume@example.com',
      password: 'Test123!@#'
    });

  authToken = registerResponse.body.token;
  userId = registerResponse.body.user.id;

  // Atualizar perfil com slug
  const profileResponse = await request(app)
    .put('/api/profile')
    .set('Authorization', `Bearer ${authToken}`)
    .send({
      slug: 'test-resume-user',
      label: 'Desenvolvedor Full Stack',
      summary: 'Desenvolvedor experiente em Node.js e React',
      phone: '(11) 98765-4321',
      website: 'https://example.com',
      location: JSON.stringify({ city: 'São Paulo', country: 'BR' })
    });

  userSlug = profileResponse.body.slug;

  // Criar dados de teste (experiências, educação, skills)
  await request(app)
    .post('/api/experiences')
    .set('Authorization', `Bearer ${authToken}`)
    .send({
      company: 'Tech Company',
      position: 'Senior Developer',
      startDate: '2020-01-01',
      endDate: '2023-12-31',
      isCurrent: false,
      description: 'Worked on various projects',
      location: 'São Paulo, SP'
    });

  await request(app)
    .post('/api/education')
    .set('Authorization', `Bearer ${authToken}`)
    .send({
      institution: 'USP',
      studyType: 'Bacharelado',
      area: 'Ciência da Computação',
      startDate: '2015-01-01',
      endDate: '2019-12-31',
      isCurrent: false,
      grade: '9.5'
    });

  await request(app)
    .post('/api/skills')
    .set('Authorization', `Bearer ${authToken}`)
    .send({
      name: 'React',
      category: 'Frontend',
      level: 'EXPERT'
    });

  await request(app)
    .post('/api/skills')
    .set('Authorization', `Bearer ${authToken}`)
    .send({
      name: 'Node.js',
      category: 'Backend',
      level: 'ADVANCED'
    });
});

afterAll(async () => {
  // Limpar dados de teste
  await prisma.skillEndorsement.deleteMany({});
  await prisma.skill.deleteMany({ where: { userId } });
  await prisma.education.deleteMany({ where: { userId } });
  await prisma.experience.deleteMany({ where: { userId } });
  await prisma.user.deleteMany({ where: { id: userId } });
  await prisma.$disconnect();
});

describe('Resume Public Routes', () => {
  describe('GET /api/cv/:slug', () => {
    test('should get resume by slug successfully', async () => {
      const response = await request(app)
        .get(`/api/cv/${userSlug}`);

      expect(response.status).toBe(200);
      expect(response.body).toHaveProperty('profile');
      expect(response.body).toHaveProperty('experiences');
      expect(response.body).toHaveProperty('education');
      expect(response.body).toHaveProperty('skills');
      expect(response.body).toHaveProperty('metadata');
    });

    test('should return profile data correctly', async () => {
      const response = await request(app)
        .get(`/api/cv/${userSlug}`);

      expect(response.status).toBe(200);
      expect(response.body.profile.name).toBe('Test Resume User');
      expect(response.body.profile.label).toBe('Desenvolvedor Full Stack');
      expect(response.body.profile.summary).toBe('Desenvolvedor experiente em Node.js e React');
    });

    test('should return experiences array', async () => {
      const response = await request(app)
        .get(`/api/cv/${userSlug}`);

      expect(response.status).toBe(200);
      expect(Array.isArray(response.body.experiences)).toBe(true);
      expect(response.body.experiences.length).toBeGreaterThan(0);
      expect(response.body.experiences[0]).toHaveProperty('company');
      expect(response.body.experiences[0]).toHaveProperty('position');
    });

    test('should return education array', async () => {
      const response = await request(app)
        .get(`/api/cv/${userSlug}`);

      expect(response.status).toBe(200);
      expect(Array.isArray(response.body.education)).toBe(true);
      expect(response.body.education.length).toBeGreaterThan(0);
      expect(response.body.education[0]).toHaveProperty('institution');
      expect(response.body.education[0]).toHaveProperty('area');
    });

    test('should return skills grouped by category', async () => {
      const response = await request(app)
        .get(`/api/cv/${userSlug}`);

      expect(response.status).toBe(200);
      expect(response.body.skills).toHaveProperty('Frontend');
      expect(response.body.skills).toHaveProperty('Backend');
      expect(Array.isArray(response.body.skills.Frontend)).toBe(true);
      expect(Array.isArray(response.body.skills.Backend)).toBe(true);
    });

    test('should return metadata with statistics', async () => {
      const response = await request(app)
        .get(`/api/cv/${userSlug}`);

      expect(response.status).toBe(200);
      expect(response.body.metadata).toHaveProperty('totalExperiences');
      expect(response.body.metadata).toHaveProperty('totalEducation');
      expect(response.body.metadata).toHaveProperty('totalSkills');
      expect(response.body.metadata).toHaveProperty('skillCategories');
      expect(response.body.metadata).toHaveProperty('lastUpdated');
      expect(response.body.metadata.totalExperiences).toBeGreaterThan(0);
      expect(response.body.metadata.totalSkills).toBeGreaterThan(0);
    });

    test('should return 404 for non-existent user', async () => {
      const response = await request(app)
        .get('/api/cv/non-existent-slug-12345');

      expect(response.status).toBe(404);
      expect(response.body).toHaveProperty('error');
    });
  });

  describe('GET /api/cv/preview/:userId', () => {
    test('should get resume preview with authentication', async () => {
      const response = await request(app)
        .get(`/api/cv/preview/${userId}`)
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
      expect(response.body).toHaveProperty('profile');
      expect(response.body).toHaveProperty('experiences');
    });

    test('should require authentication for preview', async () => {
      const response = await request(app)
        .get(`/api/cv/preview/${userId}`);

      expect(response.status).toBe(401);
    });
  });
});
