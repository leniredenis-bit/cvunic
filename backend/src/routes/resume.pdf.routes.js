import express from 'express';
import PDFDocument from 'pdfkit';
import prisma from '../config/database.js';

const router = express.Router();

/**
 * @swagger
 * /api/cv/{slug}/pdf:
 *   get:
 *     summary: Exportar currículo como PDF
 *     description: Gera um PDF profissional do currículo público
 *     tags: [Resume]
 *     parameters:
 *       - in: path
 *         name: slug
 *         required: true
 *         schema:
 *           type: string
 *         description: Slug do usuário
 *     responses:
 *       200:
 *         description: PDF gerado com sucesso
 *         content:
 *           application/pdf:
 *             schema:
 *               type: string
 *               format: binary
 *       404:
 *         description: Usuário não encontrado
 *       500:
 *         description: Erro ao gerar PDF
 */
router.get('/:slug/pdf', async (req, res) => {
  try {
    const { slug } = req.params;

    // Buscar usuário pelo slug
    const user = await prisma.user.findFirst({
      where: {
        OR: [
          { slug: slug },
          { id: slug }
        ]
      },
      include: {
        profile: true,
        experiences: {
          orderBy: [
            { isCurrent: 'desc' },
            { startDate: 'desc' }
          ]
        },
        education: {
          orderBy: [
            { isCurrent: 'desc' },
            { startDate: 'desc' }
          ]
        },
        skills: {
          orderBy: [
            { level: 'desc' },
            { name: 'asc' }
          ]
        }
      }
    });

    if (!user) {
      return res.status(404).json({ error: 'Usuário não encontrado' });
    }

    // Criar documento PDF
    const doc = new PDFDocument({
      size: 'A4',
      margins: {
        top: 50,
        bottom: 50,
        left: 50,
        right: 50
      }
    });

    // Configurar headers
    res.setHeader('Content-Type', 'application/pdf');
    res.setHeader(
      'Content-Disposition',
      `attachment; filename="${slug || user.id}-cv.pdf"`
    );

    // Pipe do PDF para a resposta
    doc.pipe(res);

    // === HEADER ===
    doc.fontSize(24)
       .font('Helvetica-Bold')
       .text(user.name, { align: 'center' });

    if (user.profile?.label) {
      doc.fontSize(14)
         .font('Helvetica')
         .fillColor('#666666')
         .text(user.profile.label, { align: 'center' });
    }

    doc.moveDown(0.5);

    // Informações de contato
    doc.fontSize(10)
       .fillColor('#333333');

    const contactInfo = [];
    if (user.email) contactInfo.push(`Email: ${user.email}`);
    if (user.profile?.phone) contactInfo.push(`Tel: ${user.profile.phone}`);
    if (user.profile?.website) contactInfo.push(`Web: ${user.profile.website}`);
    
    if (user.profile?.location) {
      try {
        const location = typeof user.profile.location === 'string'
          ? JSON.parse(user.profile.location)
          : user.profile.location;
        
        if (location.city || location.country) {
          const loc = [location.city, location.country].filter(Boolean).join(', ');
          contactInfo.push(`Local: ${loc}`);
        }
      } catch (e) {
        // Ignorar erro de parsing
      }
    }

    doc.text(contactInfo.join(' | '), { align: 'center' });
    doc.moveDown(1);

    // Linha separadora
    doc.strokeColor('#CCCCCC')
       .lineWidth(1)
       .moveTo(50, doc.y)
       .lineTo(545, doc.y)
       .stroke();

    doc.moveDown(1);

    // === SOBRE ===
    if (user.profile?.summary) {
      doc.fontSize(16)
         .font('Helvetica-Bold')
         .fillColor('#000000')
         .text('Sobre', { underline: true });

      doc.moveDown(0.5);

      doc.fontSize(11)
         .font('Helvetica')
         .fillColor('#333333')
         .text(user.profile.summary, { align: 'justify' });

      doc.moveDown(1.5);
    }

    // === EXPERIÊNCIA PROFISSIONAL ===
    if (user.experiences && user.experiences.length > 0) {
      doc.fontSize(16)
         .font('Helvetica-Bold')
         .fillColor('#000000')
         .text('Experiência Profissional', { underline: true });

      doc.moveDown(0.5);

      user.experiences.forEach((exp, index) => {
        // Posição e Empresa
        doc.fontSize(12)
           .font('Helvetica-Bold')
           .fillColor('#000000')
           .text(exp.position);

        doc.fontSize(11)
           .font('Helvetica')
           .fillColor('#444444')
           .text(exp.company);

        // Período
        const startDate = new Date(exp.startDate);
        const startStr = startDate.toLocaleDateString('pt-BR', { month: 'short', year: 'numeric' });
        let periodStr = startStr;

        if (exp.isCurrent) {
          periodStr += ' - Atual';
        } else if (exp.endDate) {
          const endDate = new Date(exp.endDate);
          const endStr = endDate.toLocaleDateString('pt-BR', { month: 'short', year: 'numeric' });
          periodStr += ' - ' + endStr;
        }

        doc.fontSize(10)
           .fillColor('#666666')
           .text(periodStr);

        if (exp.location) {
          doc.text(exp.location);
        }

        // Descrição
        if (exp.description) {
          doc.moveDown(0.3);
          doc.fontSize(10)
             .fillColor('#333333')
             .text(exp.description, { align: 'justify' });
        }

        if (index < user.experiences.length - 1) {
          doc.moveDown(1);
        }
      });

      doc.moveDown(1.5);
    }

    // === FORMAÇÃO ACADÊMICA ===
    if (user.education && user.education.length > 0) {
      // Verificar se precisa de nova página
      if (doc.y > 650) {
        doc.addPage();
      }

      doc.fontSize(16)
         .font('Helvetica-Bold')
         .fillColor('#000000')
         .text('Formação Acadêmica', { underline: true });

      doc.moveDown(0.5);

      user.education.forEach((edu, index) => {
        // Curso e Instituição
        doc.fontSize(12)
           .font('Helvetica-Bold')
           .fillColor('#000000')
           .text(`${edu.studyType} em ${edu.area}`);

        doc.fontSize(11)
           .font('Helvetica')
           .fillColor('#444444')
           .text(edu.institution);

        // Período
        const startDate = new Date(edu.startDate);
        const startYear = startDate.getFullYear();
        let periodStr = startYear.toString();

        if (edu.isCurrent) {
          periodStr += ' - Cursando';
        } else if (edu.endDate) {
          const endDate = new Date(edu.endDate);
          periodStr += ' - ' + endDate.getFullYear();
        }

        doc.fontSize(10)
           .fillColor('#666666')
           .text(periodStr);

        if (edu.grade) {
          doc.text(`Nota: ${edu.grade}`);
        }

        if (index < user.education.length - 1) {
          doc.moveDown(1);
        }
      });

      doc.moveDown(1.5);
    }

    // === HABILIDADES ===
    if (user.skills && user.skills.length > 0) {
      // Verificar se precisa de nova página
      if (doc.y > 650) {
        doc.addPage();
      }

      doc.fontSize(16)
         .font('Helvetica-Bold')
         .fillColor('#000000')
         .text('Habilidades', { underline: true });

      doc.moveDown(0.5);

      // Agrupar por categoria
      const skillsByCategory = {};
      user.skills.forEach(skill => {
        if (!skillsByCategory[skill.category]) {
          skillsByCategory[skill.category] = [];
        }
        skillsByCategory[skill.category].push(skill);
      });

      Object.entries(skillsByCategory).forEach(([category, skills]) => {
        doc.fontSize(12)
           .font('Helvetica-Bold')
           .fillColor('#000000')
           .text(category);

        doc.moveDown(0.3);

        const skillsText = skills
          .map(s => `${s.name} (${s.level})`)
          .join(' • ');

        doc.fontSize(10)
           .font('Helvetica')
           .fillColor('#333333')
           .text(skillsText);

        doc.moveDown(0.8);
      });
    }

    // === FOOTER ===
    const pageCount = doc.bufferedPageRange().count;
    for (let i = 0; i < pageCount; i++) {
      doc.switchToPage(i);
      
      const bottom = doc.page.height - 30;
      
      doc.fontSize(8)
         .fillColor('#999999')
         .text(
           `Gerado por CVUNIC | ${new Date().toLocaleDateString('pt-BR')}`,
           50,
           bottom,
           { align: 'center', width: doc.page.width - 100 }
         );

      if (user.profile?.slug) {
        doc.text(
          `cvunic.com/${user.profile.slug}`,
          50,
          bottom + 10,
          { align: 'center', width: doc.page.width - 100 }
        );
      }
    }

    // Finalizar PDF
    doc.end();

  } catch (error) {
    console.error('Erro ao gerar PDF:', error);
    res.status(500).json({ error: 'Erro ao gerar PDF' });
  }
});

export default router;
