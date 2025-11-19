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

const educationSchema = z.object({
  institution: z.string().min(2, 'Instituição deve ter no mínimo 2 caracteres'),
  area: z.string().min(2, 'Área de estudo deve ter no mínimo 2 caracteres'),
  studyType: z.string().min(2, 'Tipo de estudo é obrigatório'), // Bachelor, Master, PhD
  startDate: z.string().datetime('Data de início inválida'),
  endDate: z.string().datetime('Data de término inválida').optional().nullable(),
  isCurrent: z.boolean().default(false),
  grade: z.string().optional().nullable(),
  courses: z.array(z.string()).optional().nullable(),
});

// ========================================
// ROUTES
// ========================================

/**
 * @swagger
 * /api/education:
 *   get:
 *     summary: Listar formação acadêmica do usuário
 *     tags: [Education]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Lista de educação
 */
router.get('/', async (req, res) => {
  try {
    const education = await prisma.education.findMany({
      where: { userId: req.userId },
      orderBy: [
        { isCurrent: 'desc' },
        { startDate: 'desc' }
      ]
    });
    
    res.json({ education });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Erro ao buscar educação' });
  }
});

/**
 * @swagger
 * /api/education:
 *   post:
 *     summary: Adicionar nova formação
 *     tags: [Education]
 *     security:
 *       - bearerAuth: []
 */
router.post('/', async (req, res) => {
  try {
    const data = educationSchema.parse(req.body);
    
    if (data.isCurrent) {
      await prisma.education.updateMany({
        where: {
          userId: req.userId,
          isCurrent: true
        },
        data: {
          isCurrent: false
        }
      });
    }
    
    const education = await prisma.education.create({
      data: {
        ...data,
        userId: req.userId,
        startDate: new Date(data.startDate),
        endDate: data.endDate ? new Date(data.endDate) : null,
      }
    });
    
    res.status(201).json({
      message: 'Formação adicionada com sucesso',
      education
    });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return res.status(400).json({ error: error.errors[0].message });
    }
    console.error(error);
    res.status(500).json({ error: 'Erro ao adicionar formação' });
  }
});

/**
 * @swagger
 * /api/education/{id}:
 *   put:
 *     summary: Atualizar formação
 *     tags: [Education]
 *     security:
 *       - bearerAuth: []
 */
router.put('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const data = educationSchema.partial().parse(req.body);
    
    const existing = await prisma.education.findFirst({
      where: { id, userId: req.userId }
    });
    
    if (!existing) {
      return res.status(404).json({ error: 'Formação não encontrada' });
    }
    
    if (data.isCurrent) {
      await prisma.education.updateMany({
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
    
    const education = await prisma.education.update({
      where: { id },
      data: {
        ...data,
        startDate: data.startDate ? new Date(data.startDate) : undefined,
        endDate: data.endDate ? new Date(data.endDate) : undefined,
      }
    });
    
    res.json({
      message: 'Formação atualizada com sucesso',
      education
    });
  } catch (error) {
    if (error instanceof z.ZodError) {
      return res.status(400).json({ error: error.errors[0].message });
    }
    console.error(error);
    res.status(500).json({ error: 'Erro ao atualizar formação' });
  }
});

/**
 * @swagger
 * /api/education/{id}:
 *   delete:
 *     summary: Deletar formação
 *     tags: [Education]
 *     security:
 *       - bearerAuth: []
 */
router.delete('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    
    const existing = await prisma.education.findFirst({
      where: { id, userId: req.userId }
    });
    
    if (!existing) {
      return res.status(404).json({ error: 'Formação não encontrada' });
    }
    
    await prisma.education.delete({
      where: { id }
    });
    
    res.json({ message: 'Formação deletada com sucesso' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Erro ao deletar formação' });
  }
});

export default router;
