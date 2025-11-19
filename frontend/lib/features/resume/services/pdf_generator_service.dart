import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../data/models/resume_response.dart';

/// Serviço para geração de PDF do currículo
class PdfGeneratorService {
  /// Gera um PDF do currículo a partir dos dados
  Future<void> generateAndPrintResumePdf(ResumeResponse resume) async {
    final pdf = await _buildPdf(resume);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  /// Gera um PDF do currículo para compartilhar/salvar
  Future<void> generateAndShareResumePdf(ResumeResponse resume) async {
    final pdf = await _buildPdf(resume);
    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: '${resume.user.slug}_resume.pdf',
    );
  }

  /// Constrói o documento PDF
  Future<pw.Document> _buildPdf(ResumeResponse resume) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            _buildHeader(resume),
            pw.SizedBox(height: 20),
            if (resume.profile?.about != null && resume.profile!.about!.isNotEmpty) ...[
              _buildAboutSection(resume.profile!.about!),
              pw.SizedBox(height: 20),
            ],
            if (resume.experiences.isNotEmpty) ...[
              _buildExperiencesSection(resume.experiences),
              pw.SizedBox(height: 20),
            ],
            if (resume.education.isNotEmpty) ...[
              _buildEducationSection(resume.education),
              pw.SizedBox(height: 20),
            ],
            if (resume.skills.isNotEmpty) ...[
              _buildSkillsSection(resume.skills),
            ],
          ];
        },
        footer: (pw.Context context) {
          return _buildFooter(context);
        },
      ),
    );

    return pdf;
  }

  /// Cabeçalho com informações principais
  pw.Widget _buildHeader(ResumeResponse resume) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          resume.user.name,
          style: pw.TextStyle(
            fontSize: 28,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromHex('#1976D2'),
          ),
        ),
        if (resume.profile?.label != null) ...[
          pw.SizedBox(height: 8),
          pw.Text(
            resume.profile!.label!,
            style: pw.TextStyle(
              fontSize: 16,
              color: PdfColor.fromHex('#666666'),
            ),
          ),
        ],
        pw.SizedBox(height: 12),
        pw.Divider(color: PdfColor.fromHex('#1976D2'), thickness: 2),
        pw.SizedBox(height: 12),
        _buildContactInfo(resume),
      ],
    );
  }

  /// Informações de contato
  pw.Widget _buildContactInfo(ResumeResponse resume) {
    final contactItems = <String>[];

    if (resume.user.email.isNotEmpty) {
      contactItems.add('✉ ${resume.user.email}');
    }
    if (resume.profile?.phone != null && resume.profile!.phone!.isNotEmpty) {
      contactItems.add('☎ ${resume.profile!.phone}');
    }
    if (resume.profile?.displayLocation != null) {
      contactItems.add('📍 ${resume.profile!.displayLocation}');
    }
    if (resume.profile?.website != null && resume.profile!.website!.isNotEmpty) {
      contactItems.add('🌐 ${resume.profile!.website}');
    }

    return pw.Wrap(
      spacing: 20,
      runSpacing: 8,
      children: contactItems
          .map(
            (item) => pw.Text(
              item,
              style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
            ),
          )
          .toList(),
    );
  }

  /// Seção "Sobre"
  pw.Widget _buildAboutSection(String about) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Sobre'),
        pw.SizedBox(height: 8),
        pw.Text(
          about,
          style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey800),
          textAlign: pw.TextAlign.justify,
        ),
      ],
    );
  }

  /// Seção de experiências
  pw.Widget _buildExperiencesSection(List<ExperienceData> experiences) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Experiência Profissional'),
        pw.SizedBox(height: 8),
        ...experiences.map((exp) => _buildExperienceItem(exp)),
      ],
    );
  }

  /// Item de experiência individual
  pw.Widget _buildExperienceItem(ExperienceData exp) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text(
                  exp.role,
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.grey900,
                  ),
                ),
              ),
              pw.Text(
                exp.formattedPeriod,
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            exp.company,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#1976D2'),
            ),
          ),
          if (exp.description != null && exp.description!.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              exp.description!,
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
          ],
        ],
      ),
    );
  }

  /// Seção de educação
  pw.Widget _buildEducationSection(List<EducationData> education) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Formação Acadêmica'),
        pw.SizedBox(height: 8),
        ...education.map((edu) => _buildEducationItem(edu)),
      ],
    );
  }

  /// Item de educação individual
  pw.Widget _buildEducationItem(EducationData edu) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text(
                  edu.degree,
                  style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.grey900,
                  ),
                ),
              ),
              pw.Text(
                edu.formattedPeriod,
                style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            edu.institution,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#1976D2'),
            ),
          ),
          if (edu.description != null && edu.description!.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              edu.description!,
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
          ],
        ],
      ),
    );
  }

  /// Seção de habilidades
  pw.Widget _buildSkillsSection(List<SkillData> skills) {
    // Agrupa skills por categoria
    final groupedSkills = <String, List<SkillData>>{};
    for (final skill in skills) {
      final category = skill.category ?? 'Outras';
      groupedSkills.putIfAbsent(category, () => []).add(skill);
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Habilidades'),
        pw.SizedBox(height: 8),
        ...groupedSkills.entries.map((entry) {
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  entry.key,
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColor.fromHex('#1976D2'),
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: entry.value.map((skill) {
                    return pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: pw.BoxDecoration(
                        color: _getSkillColor(skill.level),
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                      child: pw.Text(
                        skill.name,
                        style: const pw.TextStyle(fontSize: 9, color: PdfColors.white),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  /// Título de seção
  pw.Widget _buildSectionTitle(String title) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 4),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(
            color: PdfColor.fromHex('#1976D2'),
            width: 1.5,
          ),
        ),
      ),
      child: pw.Text(
        title.toUpperCase(),
        style: pw.TextStyle(
          fontSize: 14,
          fontWeight: pw.FontWeight.bold,
          color: PdfColor.fromHex('#1976D2'),
        ),
      ),
    );
  }

  /// Rodapé
  pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.center,
      margin: const pw.EdgeInsets.only(top: 20),
      child: pw.Text(
        'Gerado por CVUNIC - Página ${context.pageNumber} de ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
      ),
    );
  }

  /// Retorna cor baseada no nível da skill
  PdfColor _getSkillColor(String? level) {
    switch (level) {
      case 'expert':
        return PdfColor.fromHex('#4CAF50'); // Verde
      case 'advanced':
        return PdfColor.fromHex('#2196F3'); // Azul
      case 'intermediate':
        return PdfColor.fromHex('#FF9800'); // Laranja
      case 'beginner':
        return PdfColor.fromHex('#9E9E9E'); // Cinza
      default:
        return PdfColor.fromHex('#607D8B'); // Cinza azulado
    }
  }
}
