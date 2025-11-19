import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/resume_provider.dart';
import '../../data/models/resume_response.dart';
import '../../services/pdf_generator_service.dart';

class ResumePreviewScreen extends StatefulWidget {
  final String slug;

  const ResumePreviewScreen({
    Key? key,
    required this.slug,
  }) : super(key: key);

  @override
  State<ResumePreviewScreen> createState() => _ResumePreviewScreenState();
}

class _ResumePreviewScreenState extends State<ResumePreviewScreen> {
  final _pdfGenerator = PdfGeneratorService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResumeProvider>().loadResumeBySlug(widget.slug);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Currículo'),
        actions: [
          Consumer<ResumeProvider>(
            builder: (context, provider, child) {
              return Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.share),
                    onPressed: provider.resumeData != null
                        ? () async {
                            try {
                              await _pdfGenerator.generateAndShareResumePdf(provider.resumeData!);
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Erro ao compartilhar PDF: $e')),
                                );
                              }
                            }
                          }
                        : null,
                    tooltip: 'Compartilhar PDF',
                  ),
                  IconButton(
                    icon: const Icon(Icons.picture_as_pdf),
                    onPressed: provider.resumeData != null
                        ? () async {
                            try {
                              await _pdfGenerator.generateAndPrintResumePdf(provider.resumeData!);
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Erro ao gerar PDF: $e')),
                                );
                              }
                            }
                          }
                        : null,
                    tooltip: 'Exportar PDF',
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: Consumer<ResumeProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Erro ao carregar currículo',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.error!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      provider.loadResumeBySlug(widget.slug);
                    },
                    child: const Text('Tentar Novamente'),
                  ),
                ],
              ),
            );
          }

          if (provider.resumeData == null) {
            return const Center(
              child: Text('Nenhum dado disponível'),
            );
          }

          return _buildResumeContent(context, provider.resumeData!);
        },
      ),
    );
  }

  Widget _buildResumeContent(BuildContext context, ResumeResponse resume) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, resume.profile),
          const SizedBox(height: 24),
          if (resume.profile.summary != null) ...[
            _buildAboutSection(context, resume.profile.summary!),
            const SizedBox(height: 24),
          ],
          if (resume.experiences.isNotEmpty) ...[
            _buildExperiencesSection(context, resume.experiences),
            const SizedBox(height: 24),
          ],
          if (resume.education.isNotEmpty) ...[
            _buildEducationSection(context, resume.education),
            const SizedBox(height: 24),
          ],
          if (resume.skills.isNotEmpty) ...[
            _buildSkillsSection(context, resume.skills),
            const SizedBox(height: 24),
          ],
          _buildMetadata(context, resume.metadata),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ProfileData profile) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            if (profile.image != null)
              CircleAvatar(
                radius: 60,
                backgroundImage: NetworkImage(profile.image!),
              )
            else
              CircleAvatar(
                radius: 60,
                child: Text(
                  profile.name.substring(0, 1).toUpperCase(),
                  style: const TextStyle(fontSize: 48),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              profile.name,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
            if (profile.label != null) ...[
              const SizedBox(height: 8),
              Text(
                profile.label!,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (profile.email.isNotEmpty)
                  _buildContactChip(Icons.email, profile.email),
                if (profile.phone != null)
                  _buildContactChip(Icons.phone, profile.phone!),
                if (profile.website != null)
                  _buildContactChip(Icons.language, profile.website!),
                if (profile.location != null &&
                    profile.location!.displayLocation.isNotEmpty)
                  _buildContactChip(
                      Icons.location_on, profile.location!.displayLocation),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactChip(IconData icon, String text) {
    return Chip(
      avatar: Icon(icon, size: 18),
      label: Text(text),
    );
  }

  Widget _buildAboutSection(BuildContext context, String summary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sobre',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              summary,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExperiencesSection(
      BuildContext context, List<ExperienceData> experiences) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Experiência Profissional',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ...experiences.map((exp) => _buildExperienceCard(context, exp)),
      ],
    );
  }

  Widget _buildExperienceCard(BuildContext context, ExperienceData exp) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exp.position,
                        style:
                            Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        exp.company,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                if (exp.isCurrent)
                  Chip(
                    label: const Text('Atual'),
                    backgroundColor: Colors.green[100],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  exp.formattedPeriod,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            if (exp.location != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    exp.location!,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
            if (exp.description != null && exp.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(exp.description!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEducationSection(
      BuildContext context, List<EducationData> education) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Formação Acadêmica',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ...education.map((edu) => _buildEducationCard(context, edu)),
      ],
    );
  }

  Widget _buildEducationCard(BuildContext context, EducationData edu) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${edu.studyType} em ${edu.area}',
                        style:
                            Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        edu.institution,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                if (edu.isCurrent)
                  Chip(
                    label: const Text('Cursando'),
                    backgroundColor: Colors.blue[100],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  edu.formattedPeriod,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
            if (edu.grade != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.grade, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    'Nota: ${edu.grade}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSkillsSection(
      BuildContext context, Map<String, List<SkillData>> skills) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Habilidades',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        ...skills.entries.map((entry) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.key,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: entry.value
                        .map((skill) => _buildSkillChip(skill))
                        .toList(),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSkillChip(SkillData skill) {
    Color chipColor;
    switch (skill.level) {
      case 'EXPERT':
        chipColor = Colors.green;
        break;
      case 'ADVANCED':
        chipColor = Colors.blue;
        break;
      case 'INTERMEDIATE':
        chipColor = Colors.orange;
        break;
      default:
        chipColor = Colors.grey;
    }

    return Chip(
      label: Text(skill.name),
      backgroundColor: chipColor.withOpacity(0.1),
      avatar: CircleAvatar(
        backgroundColor: chipColor,
        child: Text(
          skill.level.substring(0, 1),
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ),
    );
  }

  Widget _buildMetadata(BuildContext context, MetadataData metadata) {
    return Card(
      color: Colors.grey[100],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat(
                    context, metadata.totalExperiences.toString(), 'Experiências'),
                _buildStat(
                    context, metadata.totalEducation.toString(), 'Formações'),
                _buildStat(context, metadata.totalSkills.toString(), 'Skills'),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Última atualização: ${_formatDate(metadata.lastUpdated)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return isoDate;
    }
  }
}
