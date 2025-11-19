import { Router } from 'express';
import { PrismaClient } from '@prisma/client';
import { authMiddleware } from '../middleware/auth.middleware.js';

const router = Router();
const prisma = new PrismaClient();

// Todas as rotas requerem autenticação
router.use(authMiddleware);

/**
 * GET /api/users/profile
 * Retorna perfil completo do usuário autenticado
 */
router.get('/profile', async (req, res) => {
  try {
    const user = await prisma.user.findUnique({
      where: { id: req.userId },
      include: {
        profile: true,
        experiences: { orderBy: { order: 'asc' } },
        education: { orderBy: { order: 'asc' } },
        skills: true,
        certificates: true,
        badges: true
      }
    });
    
    if (!user) {
      return res.status(404).json({ error: 'Usuário não encontrado' });
    }
    
    res.json(user);
    
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Erro ao buscar perfil' });
  }
});

/**
 * PUT /api/users/profile
 * Atualiza perfil do usuário
 */
router.put('/profile', async (req, res) => {
  try {
    const { name, label, summary, phone, website, location, preferences, profiles } = req.body;
    
    const updatedProfile = await prisma.profile.update({
      where: { userId: req.userId },
      data: {
        name,
        label,
        summary,
        phone,
        website,
        location,
        preferences,
        profiles
      }
    });
    
    res.json(updatedProfile);
    
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Erro ao atualizar perfil' });
  }
});

export default router;
