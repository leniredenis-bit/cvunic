import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/models/skill_model.dart';
import '../domain/skill_provider.dart';
import 'skill_form_screen.dart';

class SkillListScreen extends StatefulWidget {
  const SkillListScreen({super.key});

  @override
  State<SkillListScreen> createState() => _SkillListScreenState();
}

class _SkillListScreenState extends State<SkillListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SkillProvider>().loadSkills();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habilidades'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToForm(context),
            tooltip: 'Adicionar Habilidade',
          ),
        ],
      ),
      body: Consumer<SkillProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.status == SkillStatus.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(provider.errorMessage ?? 'Erro desconhecido'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadSkills(),
                    child: const Text('Tentar Novamente'),
                  ),
                ],
              ),
            );
          }

          if (provider.skills.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.stars_outlined, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Nenhuma habilidade cadastrada',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _navigateToForm(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Adicionar Habilidade'),
                  ),
                ],
              ),
            );
          }

          final skillsByCategory = provider.skillsByCategory;
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: skillsByCategory.length,
            itemBuilder: (context, index) {
              final category = skillsByCategory.keys.elementAt(index);
              final skills = skillsByCategory[category]!;
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (index > 0) const SizedBox(height: 24),
                  
                  // Category Header
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Icon(Icons.folder, size: 20, color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        Text(
                          category,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${skills.length})',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Skills in this category
                  ...skills.map((skill) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _SkillCard(
                      skill: skill,
                      onEdit: () => _navigateToForm(context, skill: skill),
                      onDelete: () => _confirmDelete(context, skill.id),
                      onEndorse: () => provider.endorseSkill(skill.id),
                    ),
                  )),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _navigateToForm(BuildContext context, {SkillModel? skill}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SkillFormScreen(skill: skill),
      ),
    );
    
    if (result == true && context.mounted) {
      context.read<SkillProvider>().loadSkills();
    }
  }

  void _confirmDelete(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: const Text('Deseja realmente excluir esta habilidade?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await context.read<SkillProvider>().deleteSkill(id);
              if (context.mounted && success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Habilidade excluída com sucesso')),
                );
              }
            },
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _SkillCard extends StatelessWidget {
  final SkillModel skill;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onEndorse;

  const _SkillCard({
    required this.skill,
    required this.onEdit,
    required this.onDelete,
    required this.onEndorse,
  });

  Color _getLevelColor(SkillLevel level) {
    switch (level) {
      case SkillLevel.beginner:
        return Colors.grey;
      case SkillLevel.intermediate:
        return Colors.blue;
      case SkillLevel.advanced:
        return Colors.orange;
      case SkillLevel.expert:
        return Colors.purple;
    }
  }

  String _getLevelLabel(SkillLevel level) {
    switch (level) {
      case SkillLevel.beginner:
        return 'Iniciante';
      case SkillLevel.intermediate:
        return 'Intermediário';
      case SkillLevel.advanced:
        return 'Avançado';
      case SkillLevel.expert:
        return 'Especialista';
    }
  }

  int _getLevelStars(SkillLevel level) {
    switch (level) {
      case SkillLevel.beginner:
        return 1;
      case SkillLevel.intermediate:
        return 2;
      case SkillLevel.advanced:
        return 3;
      case SkillLevel.expert:
        return 4;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getLevelColor(skill.level).withValues(alpha: 0.2),
          child: Icon(
            Icons.code,
            color: _getLevelColor(skill.level),
          ),
        ),
        title: Text(
          skill.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Row(
          children: [
            // Stars representing level
            ...List.generate(
              4,
              (index) => Icon(
                index < _getLevelStars(skill.level) ? Icons.star : Icons.star_border,
                size: 16,
                color: _getLevelColor(skill.level),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _getLevelLabel(skill.level),
              style: TextStyle(
                color: _getLevelColor(skill.level),
                fontWeight: FontWeight.w500,
              ),
            ),
            if (skill.endorsements > 0) ...[
              const SizedBox(width: 12),
              Icon(Icons.thumb_up, size: 14, color: Colors.grey[600]),
              const SizedBox(width: 4),
              Text(
                '${skill.endorsements}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'endorse',
              child: Row(
                children: [
                  Icon(Icons.thumb_up, size: 20),
                  SizedBox(width: 8),
                  Text('Endossar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Excluir', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'edit') {
              onEdit();
            } else if (value == 'delete') {
              onDelete();
            } else if (value == 'endorse') {
              onEndorse();
            }
          },
        ),
      ),
    );
  }
}
