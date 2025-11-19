import { Router } from 'express';
import { PrismaClient } from '@prisma/client';
import { authMiddleware } from '../middleware/auth.middleware.js';

const router = Router();
const prisma = new PrismaClient();

/**
 * GET /api/resume/:slug
 * Retorna currículo público em formato JSON Resume
 */
router.get('/:slug', async (req, res) => {
  try {
    const { slug } = req.params;
    
    const user = await prisma.user.findUnique({
      where: { slug },
      include: {
        profile: true,
        experiences: { orderBy: { startDate: 'desc' } },
        education: { orderBy: { startDate: 'desc' } },
        skills: true,
        certificates: true
      }
    });
    
    if (!user || !user.isActive) {
      return res.status(404).json({ error: 'Currículo não encontrado' });
    }
    
    // Registrar visualização
    await prisma.profileView.create({
      data: {
        profileId: user.profile.id,
        ipAddress: req.ip,
        userAgent: req.headers['user-agent']
      }
    });
    
    // Formatar para JSON Resume
    const jsonResume = {
      basics: {
        name: user.profile.name,
        label: user.profile.label,
        image: user.profile.image,
        email: user.email,
        phone: user.profile.phone,
        url: user.profile.website,
        summary: user.profile.summary,
        location: user.profile.location,
        profiles: user.profile.profiles || []
      },
      work: user.experiences.map(exp => ({
        name: exp.company,
        position: exp.position,
        startDate: exp.startDate,
        endDate: exp.endDate,
        summary: exp.description,
        highlights: exp.highlights || []
      })),
      education: user.education.map(edu => ({
        institution: edu.institution,
        area: edu.area,
        studyType: edu.studyType,
        startDate: edu.startDate,
        endDate: edu.endDate,
        score: edu.grade,
        courses: edu.courses || []
      })),
      skills: user.skills.map(skill => ({
        name: skill.name,
        level: skill.level,
        keywords: [skill.category].filter(Boolean)
      })),
      certificates: user.certificates.map(cert => ({
        name: cert.name,
        issuer: cert.issuer,
        date: cert.issueDate,
        url: cert.url
      }))
    };
    
    res.json(jsonResume);
    
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Erro ao buscar currículo' });
  }
});

/**
 * GET /api/resume/:slug/export
 * Exporta currículo em diferentes formatos (PDF, TXT)
 */
router.get('/:slug/export', async (req, res) => {
  try {
    const { slug } = req.params;
    const { format = 'json' } = req.query;
    
    // Por enquanto, apenas JSON
    // TODO: Implementar PDF e TXT
    
    res.status(501).json({ error: 'Formato de exportação ainda não implementado' });
    
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Erro ao exportar currículo' });
  }
});

export default router;
