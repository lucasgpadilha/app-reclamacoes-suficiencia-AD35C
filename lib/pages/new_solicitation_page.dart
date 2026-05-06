import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repositories/solicitation_repository.dart';
import '../models/solicitation.dart';

class NewSolicitationPage extends StatefulWidget {
  const NewSolicitationPage({super.key});

  @override
  State<NewSolicitationPage> createState() => _NewSolicitationPageState();
}

class _NewSolicitationPageState extends State<NewSolicitationPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _repository = SolicitationRepository();

  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty || description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Preencha o título e a descrição'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: EdgeInsets.all(16),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        throw Exception('Faça login novamente para cadastrar');
      }

      final userName = user.userMetadata?['nome'] ?? user.email ?? 'Anônimo';

      final solicitation = Solicitation(
        id: '', // gerado pelo supabase
        title: title,
        description: description,
        latitude: 0.0, // TODO pegar localização real
        longitude: 0.0,
        userId: user.id,
        userName: userName,
        createdAt: DateTime.now(),
      );

      await _repository.create(solicitation);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Solicitação criada com sucesso!'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: EdgeInsets.all(16),
        ),
      );

      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro: ${e.toString()}'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text('Nova Solicitação'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _cadastrar,
            child: Text(
              'Cadastrar',
              style: TextStyle(
                color: _isSaving ? Colors.grey : Color(0xFF1A237E),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTitleField(),
            SizedBox(height: 16),
            _buildDescriptionField(),
            SizedBox(height: 24),
            // TODO adicionar foto e localização
            Text(
              'Foto',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A237E),
              ),
            ),
            SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  // TODO implementar câmera
                },
                icon: Icon(Icons.camera_alt),
                label: Text('Tirar Foto'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Color(0xFF1A237E),
                  side: BorderSide(color: Color(0xFF1A237E)),
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            if (_isSaving) ...[
              SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(color: Color(0xFF1A237E)),
                    SizedBox(height: 12),
                    Text(
                      'Salvando solicitação...',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTitleField() {
    return TextField(
      controller: _titleController,
      decoration: InputDecoration(
        labelText: 'Título',
        hintText: 'Descreva brevemente o problema',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }

  Widget _buildDescriptionField() {
    return TextField(
      controller: _descriptionController,
      maxLines: 5,
      decoration: InputDecoration(
        labelText: 'Descrição',
        hintText: 'Detalhe a situação...',
        alignLabelWithHint: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
    );
  }
}
