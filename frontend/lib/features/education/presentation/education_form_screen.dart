import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/models/education_model.dart';
import '../domain/education_provider.dart';

class EducationFormScreen extends StatefulWidget {
  final EducationModel? education;

  const EducationFormScreen({super.key, this.education});

  @override
  State<EducationFormScreen> createState() => _EducationFormScreenState();
}

class _EducationFormScreenState extends State<EducationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _institutionController = TextEditingController();
  final _areaController = TextEditingController();
  final _gradeController = TextEditingController();
  
  String _studyType = 'Graduação';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isCurrent = false;
  bool _isLoading = false;

  final List<String> _studyTypes = [
    'Ensino Médio',
    'Técnico',
    'Graduação',
    'Especialização',
    'MBA',
    'Mestrado',
    'Doutorado',
    'Pós-Doutorado',
  ];

  bool get isEditing => widget.education != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _institutionController.text = widget.education!.institution;
      _areaController.text = widget.education!.area;
      _gradeController.text = widget.education!.grade ?? '';
      _studyType = widget.education!.studyType;
      _startDate = widget.education!.startDate;
      _endDate = widget.education!.endDate;
      _isCurrent = widget.education!.isCurrent;
    }
  }

  @override
  void dispose() {
    _institutionController.dispose();
    _areaController.dispose();
    _gradeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Formação' : 'Nova Formação'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                value: _studyType,
                decoration: const InputDecoration(
                  labelText: 'Tipo de Formação *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school),
                ),
                items: _studyTypes.map((type) {
                  return DropdownMenuItem(value: type, child: Text(type));
                }).toList(),
                onChanged: (value) => setState(() => _studyType = value!),
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _institutionController,
                decoration: const InputDecoration(
                  labelText: 'Instituição *',
                  hintText: 'Ex: Universidade de São Paulo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Instituição é obrigatória';
                  }
                  if (value.length < 2) {
                    return 'Instituição deve ter no mínimo 2 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _areaController,
                decoration: const InputDecoration(
                  labelText: 'Área de Estudo *',
                  hintText: 'Ex: Ciência da Computação',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.book),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Área de estudo é obrigatória';
                  }
                  if (value.length < 2) {
                    return 'Área deve ter no mínimo 2 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _gradeController,
                decoration: const InputDecoration(
                  labelText: 'Nota/CRA (opcional)',
                  hintText: 'Ex: 9.5 ou A',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.grade),
                ),
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _selectDate(context, true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Data de Início *',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          _startDate != null 
                            ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                            : 'Selecione',
                          style: TextStyle(
                            color: _startDate != null ? Colors.black : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: _isCurrent ? null : () => _selectDate(context, false),
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: 'Data de Conclusão',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.calendar_today),
                          enabled: !_isCurrent,
                        ),
                        child: Text(
                          _isCurrent
                            ? 'Cursando'
                            : (_endDate != null 
                              ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                              : 'Selecione'),
                          style: TextStyle(
                            color: _isCurrent 
                              ? Colors.green 
                              : (_endDate != null ? Colors.black : Colors.grey),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              
              CheckboxListTile(
                title: const Text('Cursando atualmente'),
                value: _isCurrent,
                onChanged: (value) {
                  setState(() {
                    _isCurrent = value ?? false;
                    if (_isCurrent) {
                      _endDate = null;
                    }
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 24),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _saveEducation,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEditing ? 'Salvar Alterações' : 'Adicionar Formação'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate 
        ? (_startDate ?? DateTime.now()) 
        : (_endDate ?? DateTime.now()),
      firstDate: DateTime(1950),
      lastDate: DateTime.now().add(const Duration(days: 3650)), // +10 anos
    );
    
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _saveEducation() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    
    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione a data de início')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final provider = context.read<EducationProvider>();
    bool success;

    if (isEditing) {
      success = await provider.updateEducation(widget.education!.id, {
        'institution': _institutionController.text,
        'area': _areaController.text,
        'studyType': _studyType,
        'startDate': _startDate!.toIso8601String(),
        if (_endDate != null) 'endDate': _endDate!.toIso8601String(),
        'isCurrent': _isCurrent,
        if (_gradeController.text.isNotEmpty) 'grade': _gradeController.text,
      });
    } else {
      success = await provider.createEducation(
        institution: _institutionController.text,
        area: _areaController.text,
        studyType: _studyType,
        startDate: _startDate!,
        endDate: _endDate,
        isCurrent: _isCurrent,
        grade: _gradeController.text.isEmpty ? null : _gradeController.text,
      );
    }

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing 
              ? 'Formação atualizada com sucesso' 
              : 'Formação adicionada com sucesso'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Erro ao salvar formação'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
