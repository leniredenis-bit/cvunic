import { Router } from 'express';
import { authMiddleware } from '../middleware/auth.middleware.js';
import { upload, deleteOldPhoto } from '../config/multer.config.js';
import { PrismaClient } from '@prisma/client';

const router = Router();
const prisma = new PrismaClient();

/**
 * @swagger
 * /api/upload/profile-photo:
 *   post:
 *     summary: Upload de foto de perfil
 *     tags: [Upload]
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         multipart/form-data:
 *           schema:
 *             type: object
 *             properties:
 *               photo:
 *                 type: string
 *                 format: binary
 *                 description: Imagem do perfil (JPEG, PNG, GIF, WebP - máx 5MB)
 *     responses:
 *       200:
 *         description: Upload realizado com sucesso
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 message:
 *                   type: string
 *                   example: "Foto de perfil atualizada com sucesso"
 *                 photoUrl:
 *                   type: string
 *                   example: "/uploads/profiles/user123_1234567890.jpg"
 *       400:
 *         description: Nenhum arquivo enviado ou formato inválido
 *       401:
 *         description: Não autorizado
 *       413:
 *         description: Arquivo muito grande (máximo 5MB)
 */
router.post('/profile-photo', authMiddleware, upload.single('photo'), async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ message: 'Nenhum arquivo enviado' });
    }

    const userId = req.userId;

    // Buscar foto antiga do perfil
    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: { photoUrl: true },
    });

    // Deletar foto antiga se existir
    if (user?.photoUrl) {
      deleteOldPhoto(user.photoUrl);
    }

    // URL pública da nova foto
    const photoUrl = `/uploads/profiles/${req.file.filename}`;

    // Atualizar URL da foto no banco
    await prisma.user.update({
      where: { id: userId },
      data: { photoUrl },
    });

    res.json({
      message: 'Foto de perfil atualizada com sucesso',
      photoUrl,
    });
  } catch (error) {
    console.error('Erro no upload de foto:', error);
    res.status(500).json({ message: error.message || 'Erro ao fazer upload da foto' });
  }
});

/**
 * @swagger
 * /api/upload/profile-photo:
 *   delete:
 *     summary: Remover foto de perfil
 *     tags: [Upload]
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Foto removida com sucesso
 *       401:
 *         description: Não autorizado
 *       404:
 *         description: Usuário não possui foto de perfil
 */
router.delete('/profile-photo', authMiddleware, async (req, res) => {
  try {
    const userId = req.userId;

    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: { photoUrl: true },
    });

    if (!user?.photoUrl) {
      return res.status(404).json({ message: 'Usuário não possui foto de perfil' });
    }

    // Deletar arquivo físico
    deleteOldPhoto(user.photoUrl);

    // Remover URL do banco
    await prisma.user.update({
      where: { id: userId },
      data: { photoUrl: null },
    });

    res.json({ message: 'Foto de perfil removida com sucesso' });
  } catch (error) {
    console.error('Erro ao remover foto:', error);
    res.status(500).json({ message: error.message || 'Erro ao remover foto' });
  }
});

export default router;
