import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/models/skill_model.dart';
import '../domain/skill_provider.dart';

class SkillFormScreen extends StatefulWidget {
  final SkillModel? skill;

  const SkillFormScreen({super.key, this.skill});

  @override
  State<SkillFormScreen> createState() => _SkillFormScreenState();
}

class _SkillFormScreenState extends State<SkillFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  
  SkillLevel _level = SkillLevel.intermediate;
  bool _isLoading = false;

  final List<String> _suggestedCategories = [
    'Frontend',
    'Backend',
    'Mobile',
    'DevOps',
    'Database',
    'Cloud',
    'Design',
    'Soft Skills',
    'Ferramentas',
    'Idiomas',
  ];

  bool get isEditing => widget.skill != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _nameController.text = widget.skill!.name;
      _categoryController.text = widget.skill!.category ?? '';
      _level = widget.skill!.level;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Habilidade' : 'Nova Habilidade'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nome da Habilidade *',
                  hintText: 'Ex: JavaScript, Python, Docker',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.code),
                ),
                textCapitalization: TextCapitalization.words,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nome é obrigatório';
                  }
                  if (value.length < 2) {
                    return 'Nome deve ter no mínimo 2 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Category with autocomplete suggestions
              Autocomplete<String>(
                initialValue: TextEditingValue(text: _categoryController.text),
                optionsBuilder: (TextEditingValue textEditingValue) {
                  if (textEditingValue.text.isEmpty) {
                    return _suggestedCategories;
                  }
                  return _suggestedCategories.where((String option) {
                    return option.toLowerCase().contains(textEditingValue.text.toLowerCase());
                  });
                },
                onSelected: (String selection) {
                  _categoryController.text = selection;
                },
                fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                  return TextFormField(
                    controller: controller,
                    focusNode: focusNode,
                    decoration: const InputDecoration(
                      labelText: 'Categoria (opcional)',
                      hintText: 'Ex: Frontend, Backend, DevOps',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.folder),
                      helperText: 'Selecione ou digite uma categoria',
                    ),
                    onChanged: (value) => _categoryController.text = value,
                  );
                },
              ),
              const SizedBox(height: 24),
              
              // Level Selector
              const Text(
                'Nível de Proficiência *',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              
              _LevelSelector(
                selectedLevel: _level,
                onChanged: (level) => setState(() => _level = level),
              ),
              
              const SizedBox(height: 32),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _saveSkill,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEditing ? 'Salvar Alterações' : 'Adicionar Habilidade'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveSkill() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    final provider = context.read<SkillProvider>();
    bool success;

    if (isEditing) {
      success = await provider.updateSkill(
        widget.skill!.id,
        name: _nameController.text,
        level: _level,
        category: _categoryController.text.isEmpty ? null : _categoryController.text,
      );
    } else {
      success = await provider.createSkill(
        name: _nameController.text,
        level: _level,
        category: _categoryController.text.isEmpty ? null : _categoryController.text,
      );
    }

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing 
              ? 'Habilidade atualizada com sucesso' 
              : 'Habilidade adicionada com sucesso'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Erro ao salvar habilidade'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class _LevelSelector extends StatelessWidget {
  final SkillLevel selectedLevel;
  final ValueChanged<SkillLevel> onChanged;

  const _LevelSelector({
    required this.selectedLevel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _LevelOption(
          level: SkillLevel.beginner,
          label: 'Iniciante',
          description: 'Conhecimento básico, ainda aprendendo',
          icon: Icons.looks_one,
          color: Colors.grey,
          isSelected: selectedLevel == SkillLevel.beginner,
          onTap: () => onChanged(SkillLevel.beginner),
        ),
        const SizedBox(height: 8),
        _LevelOption(
          level: SkillLevel.intermediate,
          label: 'Intermediário',
          description: 'Uso com confiança em projetos reais',
          icon: Icons.looks_two,
          color: Colors.blue,
          isSelected: selectedLevel == SkillLevel.intermediate,
          onTap: () => onChanged(SkillLevel.intermediate),
        ),
        const SizedBox(height: 8),
        _LevelOption(
          level: SkillLevel.advanced,
          label: 'Avançado',
          description: 'Domínio profundo, resolvo problemas complexos',
          icon: Icons.looks_3,
          color: Colors.orange,
          isSelected: selectedLevel == SkillLevel.advanced,
          onTap: () => onChanged(SkillLevel.advanced),
        ),
        const SizedBox(height: 8),
        _LevelOption(
          level: SkillLevel.expert,
          label: 'Especialista',
          description: 'Referência na área, mentor de outros',
          icon: Icons.looks_4,
          color: Colors.purple,
          isSelected: selectedLevel == SkillLevel.expert,
          onTap: () => onChanged(SkillLevel.expert),
        ),
      ],
    );
  }
}

class _LevelOption extends StatelessWidget {
  final SkillLevel level;
  final String label;
  final String description;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _LevelOption({
    required this.level,
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? color.withValues(alpha: 0.1) : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isSelected ? color : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: color, size: 24),
          ],
        ),
      ),
    );
  }
}
