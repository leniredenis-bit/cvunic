import { Router } from 'express';
import { z } from 'zod';
import { PrismaClient } from '@prisma/client';
import { authMiddleware } from '../middleware/auth.middleware.js';

const router = Router();
const prisma = new PrismaClient();

// Aplicar autenticação em todas as rotas
router.use(authMiddleware);

// ========================================
// VALIDATION SCHEMAS
// ========================================

const experienceSchema = z.object({
  position: z.string().min(2, 'Cargo deve ter no mínimo 2 caracteres'),
  company: z.string().min(2, 'Empresa deve ter no mínimo 2 caracteres'),
  location: z.string().optional(),
  startDate: z.string().datetime('Data de início inválida'),
  endDate: z.string().datetime('Data de término inválida').optional().nullable(),
  isCurrent: z.boolean().default(false),
  description: z.string().optional().nullable(),
  highlights: z.array(z.string()).optional().nullable(),
});

// ========================================
// ROUTES
// ========================================

/**
 * @swagger
 * /api/experiences:
 *   get:
 *     summary: Listar experiências do usuário
 *     tags: [Experiences]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Lista de experiências
 *       401:
 *         description: Não autenticado
 */
router.get('/', async (req, res) => {
  try {
    const experiences = await prisma.experience.findMany({
      where: { userId: req.userId },
      orderBy: [
        { isCurrent: 'desc' },
        { startDate: 'desc' }
      ]
    });
    
    res.json({ experiences });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Erro ao buscar experiências' });
  }
});

/**
 * @swagger
 * /api/experiences:
 *   post:
 *     summary: Adicionar nova experiência
 *     tags: [Experiences]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required:
 *               - position
 *               - company
 *               - startDate
 *             properties:
 *               position:
 *                 type: string
 *                 example: Desenvolvedor Full Stack
 *               company:
 *                 type: string
 *                 example: Tech Corp
 *               location:
 *                 type: string
 *                 example: São Paulo, SP
 *               startDate:
 *                 type: string
 *                 format: date-time
 *               endDate:
 *                 type: string
 *                 format: date-time
 *               isCurrent:
 *                 type: boolean
 *               description:
 *                 type: string
 *               highlights:
 *                 type: array
 *                 items:
 *                   type: string
 *     responses:
 *       201:
 *         description: Experiência criada
 *       400:
 *         description: Dados inválidos
 */
router.post('/', async (req, res) => {
  try {
    const data = experienceSchema.parse(req.body);
    
    // Se isCurrent = true, desmarcar outras como current
    if (data.isCurrent) {
      await prisma.experience.updateMany({
        where: {
          userId: req.userId,
          isCurrent: true
        },
        data: {
          isCurrent: false
        }
      });
    }
    
    const experience = await prisma.experience.create({
      data: {
        ...data,
        userId: req.userId,
        startDate: new Date(data.startDate),
        endDate: data.endDate ? new Date(data.endDate) : null,
      }
    });
    
    res.status(201).json({
      message: 'Experiência adicionada com sucesso',
      experience
    });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return res.status(400).json({ error: error.errors[0].message });
    }
    console.error(error);
    res.status(500).json({ error: 'Erro ao adicionar experiência' });
  }
});

/**
 * @swagger
 * /api/experiences/{id}:
 *   put:
 *     summary: Atualizar experiência
 *     tags: [Experiences]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *     responses:
 *       200:
 *         description: Experiência atualizada
 *       404:
 *         description: Experiência não encontrada
 */
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const data = experienceSchema.partial().parse(req.body);
    
    // Verificar se a experiência pertence ao usuário
    const existing = await prisma.experience.findFirst({
      where: { id, userId: req.userId }
    });
    
    if (!existing) {
      return res.status(404).json({ error: 'Experiência não encontrada' });
    }
    
    // Se isCurrent = true, desmarcar outras
    if (data.isCurrent) {
      await prisma.experience.updateMany({
        where: {
          userId: req.userId,
          isCurrent: true,
          id: { not: id }
        },
        data: {
          isCurrent: false
        }
      });
    }
    
    const experience = await prisma.experience.update({
      where: { id },
      data: {
        ...data,
        startDate: data.startDate ? new Date(data.startDate) : undefined,
        endDate: data.endDate ? new Date(data.endDate) : undefined,
      }
    });
    
    res.json({
      message: 'Experiência atualizada com sucesso',
      experience
    });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return res.status(400).json({ error: error.errors[0].message });
    }
    console.error(error);
    res.status(500).json({ error: 'Erro ao atualizar experiência' });
  }
});

/**
 * @swagger
 * /api/experiences/{id}:
 *   delete:
 *     summary: Deletar experiência
 *     tags: [Experiences]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *     responses:
 *       200:
 *         description: Experiência deletada
 *       404:
 *         description: Experiência não encontrada
 */
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    // Verificar se a experiência pertence ao usuário
    const existing = await prisma.experience.findFirst({
      where: { id, userId: req.userId }
    });
    
    if (!existing) {
      return res.status(404).json({ error: 'Experiência não encontrada' });
    }
    
    await prisma.experience.delete({
      where: { id }
    });
    
    res.json({ message: 'Experiência deletada com sucesso' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Erro ao deletar experiência' });
  }
});

export default router;
