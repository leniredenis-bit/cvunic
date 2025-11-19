import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/models/experience_model.dart';
import '../domain/experience_provider.dart';

class ExperienceFormScreen extends StatefulWidget {
  final ExperienceModel? experience;

  const ExperienceFormScreen({super.key, this.experience});

  @override
  State<ExperienceFormScreen> createState() => _ExperienceFormScreenState();
}

class _ExperienceFormScreenState extends State<ExperienceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _positionController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isCurrent = false;
  bool _isLoading = false;

  bool get isEditing => widget.experience != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _positionController.text = widget.experience!.position;
      _companyController.text = widget.experience!.company;
      _locationController.text = widget.experience!.location ?? '';
      _descriptionController.text = widget.experience!.description ?? '';
      _startDate = widget.experience!.startDate;
      _endDate = widget.experience!.endDate;
      _isCurrent = widget.experience!.isCurrent;
    }
  }

  @override
  void dispose() {
    _positionController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Experiência' : 'Nova Experiência'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _positionController,
                decoration: const InputDecoration(
                  labelText: 'Cargo *',
                  hintText: 'Ex: Desenvolvedor Full Stack',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.work),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Cargo é obrigatório';
                  }
                  if (value.length < 2) {
                    return 'Cargo deve ter no mínimo 2 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _companyController,
                decoration: const InputDecoration(
                  labelText: 'Empresa *',
                  hintText: 'Ex: Tech Corp',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.business),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Empresa é obrigatória';
                  }
                  if (value.length < 2) {
                    return 'Empresa deve ter no mínimo 2 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Localização',
                  hintText: 'Ex: São Paulo, SP',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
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
                          labelText: 'Data de Término',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.calendar_today),
                          enabled: !_isCurrent,
                        ),
                        child: Text(
                          _isCurrent
                            ? 'Atual'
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
                title: const Text('Trabalho atual'),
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
              const SizedBox(height: 16),
              
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  hintText: 'Descreva suas responsabilidades e conquistas',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 5,
              ),
              const SizedBox(height: 24),
              
              ElevatedButton(
                onPressed: _isLoading ? null : _saveExperience,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEditing ? 'Salvar Alterações' : 'Adicionar Experiência'),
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
      lastDate: DateTime.now(),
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

  Future<void> _saveExperience() async {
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

    final provider = context.read<ExperienceProvider>();
    bool success;

    if (isEditing) {
      success = await provider.updateExperience(
        widget.experience!.id,
        position: _positionController.text,
        company: _companyController.text,
        location: _locationController.text.isEmpty ? null : _locationController.text,
        startDate: _startDate!,
        endDate: _endDate,
        isCurrent: _isCurrent,
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
      );
    } else {
      success = await provider.createExperience(
        position: _positionController.text,
        company: _companyController.text,
        location: _locationController.text.isEmpty ? null : _locationController.text,
        startDate: _startDate!,
        endDate: _endDate,
        isCurrent: _isCurrent,
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
      );
    }

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEditing 
              ? 'Experiência atualizada com sucesso' 
              : 'Experiência adicionada com sucesso'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Erro ao salvar experiência'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
