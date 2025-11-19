import { Router } from 'express';
import { z } from 'zod';
import { PrismaClient } from '@prisma/client';
import { authMiddleware } from '../middleware/auth.middleware.js';

const router = Router();
const prisma = new PrismaClient();

router.use(authMiddleware);

// ========================================
// VALIDATION SCHEMAS
// ========================================

const skillSchema = z.object({
  name: z.string().min(2, 'Nome da habilidade deve ter no mínimo 2 caracteres'),
  level: z.enum(['BEGINNER', 'INTERMEDIATE', 'ADVANCED', 'EXPERT']).default('INTERMEDIATE'),
  category: z.string().optional().nullable(),
  standardName: z.string().optional().nullable(),
});

// ========================================
// ROUTES
// ========================================

/**
 * @swagger
 * /api/skills:
 *   get:
 *     summary: Listar habilidades do usuário
 *     tags: [Skills]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: query
 *         name: category
 *         schema:
 *           type: string
 *         description: Filtrar por categoria
 *     responses:
 *       200:
 *         description: Lista de habilidades
 */
router.get('/', async (req, res) => {
  try {
    const { category } = req.query;
    
    const where = {
      userId: req.userId,
      ...(category && { category })
    };
    
    const skills = await prisma.skill.findMany({
      where,
      orderBy: [
        { level: 'desc' },
        { name: 'asc' }
      ]
    });
    
    res.json({ skills });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Erro ao buscar habilidades' });
  }
});

/**
 * @swagger
 * /api/skills:
 *   post:
 *     summary: Adicionar nova habilidade
 *     tags: [Skills]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - name
 *             properties:
 *               name:
 *                 type: string
 *                 example: JavaScript
 *               level:
 *                 type: string
 *                 enum: [BEGINNER, INTERMEDIATE, ADVANCED, EXPERT]
 *                 example: ADVANCED
 *               category:
 *                 type: string
 *                 example: Frontend
 */
router.post('/', async (req, res) => {
  try {
    const data = skillSchema.parse(req.body);
    
    // Verificar se skill já existe
    const existing = await prisma.skill.findUnique({
      where: {
        userId_name: {
          userId: req.userId,
          name: data.name
        }
      }
    });
    
    if (existing) {
      return res.status(400).json({ error: 'Habilidade já cadastrada' });
    }
    
    const skill = await prisma.skill.create({
      data: {
        ...data,
        userId: req.userId,
      }
    });
    
    res.status(201).json({
      message: 'Habilidade adicionada com sucesso',
      skill
    });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return res.status(400).json({ error: error.errors[0].message });
    }
    console.error(error);
    res.status(500).json({ error: 'Erro ao adicionar habilidade' });
  }
});

/**
 * @swagger
 * /api/skills/{id}:
 *   put:
 *     summary: Atualizar habilidade
 *     tags: [Skills]
 *     security:
 *       - bearerAuth: []
 */
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const data = skillSchema.partial().parse(req.body);
    
    const existing = await prisma.skill.findFirst({
      where: { id, userId: req.userId }
    });
    
    if (!existing) {
      return res.status(404).json({ error: 'Habilidade não encontrada' });
    }
    
    const skill = await prisma.skill.update({
      where: { id },
      data
    });
    
    res.json({
      message: 'Habilidade atualizada com sucesso',
      skill
    });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return res.status(400).json({ error: error.errors[0].message });
    }
    console.error(error);
    res.status(500).json({ error: 'Erro ao atualizar habilidade' });
  }
});

/**
 * @swagger
 * /api/skills/{id}:
 *   delete:
 *     summary: Deletar habilidade
 *     tags: [Skills]
 *     security:
 *       - bearerAuth: []
 */
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const existing = await prisma.skill.findFirst({
      where: { id, userId: req.userId }
    });
    
    if (!existing) {
      return res.status(404).json({ error: 'Habilidade não encontrada' });
    }
    
    await prisma.skill.delete({
      where: { id }
    });
    
    res.json({ message: 'Habilidade deletada com sucesso' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Erro ao deletar habilidade' });
  }
});

/**
 * @swagger
 * /api/skills/{id}/endorse:
 *   post:
 *     summary: Adicionar endorsement a uma habilidade
 *     tags: [Skills]
 *     security:
 *       - bearerAuth: []
 */
router.post('/:id/endorse', async (req, res) => {
  try {
    const { id } = req.params;
    
    const skill = await prisma.skill.findUnique({
      where: { id }
    });
    
    if (!skill) {
      return res.status(404).json({ error: 'Habilidade não encontrada' });
    }
    
    const updated = await prisma.skill.update({
      where: { id },
      data: {
        endorsements: { increment: 1 }
      }
    });
    
    res.json({
      message: 'Endorsement adicionado',
      skill: updated
    });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Erro ao adicionar endorsement' });
  }
});

export default router;
