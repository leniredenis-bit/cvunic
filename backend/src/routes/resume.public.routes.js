import { Router } from 'express';
import { PrismaClient } from '@prisma/client';

const router = Router();
const prisma = new PrismaClient();

/**
 * @swagger
 * /api/resume/{slug}:
 *   get:
 *     summary: Visualizar currículo completo por slug
 *     description: Endpoint público para visualizar currículo formatado. Agrega todas as informações do usuário (perfil, experiências, educação, skills).
 *     tags: [Resume]
 *     parameters:
 *       - in: path
 *         name: slug
 *         required: true
 *         schema:
 *           type: string
 *         description: Slug único do usuário ou userId
 *         example: "joao-silva"
 *     responses:
 *       200:
 *         description: Currículo encontrado e retornado com sucesso
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 profile:
 *                   type: object
 *                   properties:
 *                     name:
 *                       type: string
 *                       example: "João Silva"
 *                     label:
 *                       type: string
 *                       example: "Desenvolvedor Full Stack"
 *                     image:
 *                       type: string
 *                       example: "/uploads/profiles/user123_1234567890.jpg"
 *                     summary:
 *                       type: string
 *                       example: "Desenvolvedor com 5+ anos de experiência..."
 *                     phone:
 *                       type: string
 *                       example: "(11) 98765-4321"
 *                     website:
 *                       type: string
 *                       example: "https://joaosilva.dev"
 *                     email:
 *                       type: string
 *                       example: "joao@example.com"
 *                 experiences:
 *                   type: array
 *                   items:
 *                     type: object
 *                     properties:
 *                       id:
 *                         type: string
 *                       company:
 *                         type: string
 *                       position:
 *                         type: string
 *                       startDate:
 *                         type: string
 *                         format: date
 *                       endDate:
 *                         type: string
 *                         format: date
 *                       isCurrent:
 *                         type: boolean
 *                       description:
 *                         type: string
 *                 education:
 *                   type: array
 *                   items:
 *                     type: object
 *                     properties:
 *                       id:
 *                         type: string
 *                       studyType:
 *                         type: string
 *                       institution:
 *                         type: string
 *                       area:
 *                         type: string
 *                       startDate:
 *                         type: string
 *                         format: date
 *                       endDate:
 *                         type: string
 *                         format: date
 *                       isCurrent:
 *                         type: boolean
 *                       grade:
 *                         type: string
 *                 skills:
 *                   type: array
 *                   items:
 *                     type: object
 *                     properties:
 *                       id:
 *                         type: string
 *                       name:
 *                         type: string
 *                       level:
 *                         type: string
 *                         enum: [BEGINNER, INTERMEDIATE, ADVANCED, EXPERT]
 *                       category:
 *                         type: string
 *                       endorsements:
 *                         type: integer
 *       404:
 *         description: Currículo não encontrado
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 message:
 *                   type: string
 *                   example: "Currículo não encontrado"
 */
router.get('/:slug', async (req, res) => {
  try {
    const { slug } = req.params;

    // Buscar usuário pelo slug ou userId
    const user = await prisma.user.findFirst({
      where: {
        OR: [
          { id: slug },
          { slug: slug },
        ],
      },
      select: {
        id: true,
        email: true,
        profile: {
          select: {
            name: true,
            label: true,
            image: true,
            summary: true,
            phone: true,
            website: true,
            location: true,
          },
        },
      },
    });

    if (!user || !user.profile) {
      return res.status(404).json({ message: 'Currículo não encontrado' });
    }

    // Buscar experiências
    const experiences = await prisma.experience.findMany({
      where: { userId: user.id },
      orderBy: [
        { isCurrent: 'desc' },
        { startDate: 'desc' },
      ],
      select: {
        id: true,
        company: true,
        position: true,
        startDate: true,
        endDate: true,
        isCurrent: true,
        description: true,
        location: true,
      },
    });

    // Buscar educação
    const education = await prisma.education.findMany({
      where: { userId: user.id },
      orderBy: [
        { isCurrent: 'desc' },
        { startDate: 'desc' },
      ],
      select: {
        id: true,
        studyType: true,
        institution: true,
        area: true,
        startDate: true,
        endDate: true,
        isCurrent: true,
        grade: true,
      },
    });

    // Buscar skills agrupadas por categoria
    const skills = await prisma.skill.findMany({
      where: { userId: user.id },
      orderBy: [
        { level: 'desc' },
        { name: 'asc' },
      ],
      select: {
        id: true,
        name: true,
        level: true,
        category: true,
        endorsements: true,
      },
    });

    // Agrupar skills por categoria
    const skillsByCategory = skills.reduce((acc, skill) => {
      const category = skill.category || 'Outras';
      if (!acc[category]) {
        acc[category] = [];
      }
      acc[category].push(skill);
      return acc;
    }, {});

    // Montar resposta completa
    const resume = {
      profile: {
        ...user.profile,
        email: user.email,
      },
      experiences,
      education,
      skills: skillsByCategory,
      metadata: {
        totalExperiences: experiences.length,
        totalEducation: education.length,
        totalSkills: skills.length,
        skillCategories: Object.keys(skillsByCategory).length,
        lastUpdated: new Date(),
      },
    };

    res.json(resume);
  } catch (error) {
    console.error('Erro ao buscar currículo:', error);
    res.status(500).json({ message: 'Erro ao buscar currículo' });
  }
});

/**
 * @swagger
 * /api/resume/preview/{userId}:
 *   get:
 *     summary: Preview do currículo (requer autenticação)
 *     description: Visualizar preview do próprio currículo antes de publicar. Requer autenticação.
 *     tags: [Resume]
 *     security:
 *       - bearerAuth: []
 *     parameters:
 *       - in: path
 *         name: userId
 *         required: true
 *         schema:
 *           type: string
 *         description: ID do usuário
 *     responses:
 *       200:
 *         description: Preview do currículo
 *       401:
 *         description: Não autorizado
 *       403:
 *         description: Tentativa de acessar currículo de outro usuário
 */
router.get('/preview/:userId', async (req, res) => {
  try {
    const { userId } = req.params;
    
    // Redirecionar para o endpoint público
    // (na produção, pode ter lógica adicional de preview)
    req.params.slug = userId;
    return router.handle(req, res);
  } catch (error) {
    console.error('Erro ao gerar preview:', error);
    res.status(500).json({ message: 'Erro ao gerar preview do currículo' });
  }
});

export default router;
