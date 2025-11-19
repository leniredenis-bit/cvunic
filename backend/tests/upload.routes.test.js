import { describe, test, expect, beforeAll, afterAll } from '@jest/globals';
import request from 'supertest';
import app from '../src/server.js';
import prisma from '../src/config/database.js';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

let authToken;
let userId;
let uploadedFilename;

beforeAll(async () => {
  // Criar usuário de teste
  await prisma.user.deleteMany({ where: { email: 'test-upload@example.com' } });

  const registerResponse = await request(app)
    .post('/api/auth/register')
    .send({
      name: 'Test Upload User',
      email: 'test-upload@example.com',
      password: 'Test123!@#'
    });

  authToken = registerResponse.body.token;
  userId = registerResponse.body.user.id;

  // Criar diretório de uploads de teste se não existir
  const uploadsDir = path.join(__dirname, '..', 'uploads', 'profiles');
  if (!fs.existsSync(uploadsDir)) {
    fs.mkdirSync(uploadsDir, { recursive: true });
  }
});

afterAll(async () => {
  // Limpar arquivo de teste se foi criado
  if (uploadedFilename) {
    const filePath = path.join(__dirname, '..', 'uploads', 'profiles', uploadedFilename);
    if (fs.existsSync(filePath)) {
      fs.unlinkSync(filePath);
    }
  }

  // Limpar usuário de teste
  await prisma.user.deleteMany({ where: { id: userId } });
  await prisma.$disconnect();
});

describe('Upload Routes', () => {
  describe('POST /api/upload', () => {
    test('should upload image successfully', async () => {
      // Criar uma imagem de teste (1x1 pixel PNG)
      const testImageBuffer = Buffer.from(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
        'base64'
      );

      const response = await request(app)
        .post('/api/upload')
        .set('Authorization', `Bearer ${authToken}`)
        .attach('file', testImageBuffer, 'test-image.png');

      expect(response.status).toBe(200);
      expect(response.body).toHaveProperty('url');
      expect(response.body.url).toContain('/uploads/profiles/');

      // Extrair filename da URL
      uploadedFilename = response.body.url.split('/').pop();
    });

    test('should require authentication', async () => {
      const testImageBuffer = Buffer.from(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
        'base64'
      );

      const response = await request(app)
        .post('/api/upload')
        .attach('file', testImageBuffer, 'test-image.png');

      expect(response.status).toBe(401);
    });

    test('should reject non-image files', async () => {
      const testTextBuffer = Buffer.from('This is a text file', 'utf-8');

      const response = await request(app)
        .post('/api/upload')
        .set('Authorization', `Bearer ${authToken}`)
        .attach('file', testTextBuffer, 'test-file.txt');

      expect(response.status).toBe(400);
      expect(response.body).toHaveProperty('error');
    });

    test('should reject files larger than limit', async () => {
      // Criar buffer maior que 5MB (5 * 1024 * 1024 bytes)
      const largeBuffer = Buffer.alloc(6 * 1024 * 1024);

      const response = await request(app)
        .post('/api/upload')
        .set('Authorization', `Bearer ${authToken}`)
        .attach('file', largeBuffer, 'large-image.png');

      expect(response.status).toBe(400);
    });

    test('should require file in request', async () => {
      const response = await request(app)
        .post('/api/upload')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(400);
    });
  });

  describe('DELETE /api/upload/:filename', () => {
    test('should delete uploaded file', async () => {
      if (!uploadedFilename) {
        // Upload uma imagem primeiro
        const testImageBuffer = Buffer.from(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
          'base64'
        );

        const uploadResponse = await request(app)
          .post('/api/upload')
          .set('Authorization', `Bearer ${authToken}`)
          .attach('file', testImageBuffer, 'test-delete.png');

        uploadedFilename = uploadResponse.body.url.split('/').pop();
      }

      const response = await request(app)
        .delete(`/api/upload/${uploadedFilename}`)
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(200);
      expect(response.body).toHaveProperty('message');

      // Verificar se arquivo foi deletado
      const filePath = path.join(__dirname, '..', 'uploads', 'profiles', uploadedFilename);
      expect(fs.existsSync(filePath)).toBe(false);

      uploadedFilename = null; // Resetar para não tentar deletar novamente no afterAll
    });

    test('should require authentication', async () => {
      const response = await request(app)
        .delete('/api/upload/test-file.png');

      expect(response.status).toBe(401);
    });

    test('should return 404 for non-existent file', async () => {
      const response = await request(app)
        .delete('/api/upload/non-existent-file.png')
        .set('Authorization', `Bearer ${authToken}`);

      expect(response.status).toBe(404);
    });
  });
});
