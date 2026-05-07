import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/solicitation.dart';
import '../repositories/solicitation_repository.dart';

class EditSolicitationPage extends StatefulWidget {
  final Solicitation solicitation;
  const EditSolicitationPage({super.key, required this.solicitation});

  @override
  State<EditSolicitationPage> createState() => _EditSolicitationPageState();
}

class _EditSolicitationPageState extends State<EditSolicitationPage> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  final _repository = SolicitationRepository();

  File? _novaFoto;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.solicitation.title);
    _descriptionController = TextEditingController(text: widget.solicitation.description);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _trocarFoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() {
        _novaFoto = File(image.path);
      });
    }
  }

  Future<void> _salvar() async {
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
      Map<String, dynamic> updates = {
        'title': title,
        'description': description,
      };

      // se trocou a foto, faz upload da nova
      if (_novaFoto != null) {
        final user = Supabase.instance.client.auth.currentUser!;
        final photoUrl = await _repository.uploadPhoto(user.id, _novaFoto!);
        updates['photo_url'] = photoUrl;
      }

      await _repository.update(widget.solicitation.id, updates);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Solicitação atualizada!'),
          backgroundColor: Colors.green.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: EdgeInsets.all(16),
        ),
      );

      context.pop(true); // true = indicar que editou
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao atualizar: ${e.toString()}'),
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
        title: Text('Editar Solicitação'),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _salvar,
            child: Text(
              'Salvar',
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
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: 'Descrição',
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            SizedBox(height: 24),
            // foto atual ou nova
            Text(
              'Foto',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A237E),
              ),
            ),
            SizedBox(height: 8),
            if (_novaFoto != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  _novaFoto!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            else if (widget.solicitation.photoUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  widget.solicitation.photoUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _trocarFoto,
                icon: Icon(Icons.camera_alt),
                label: Text('Trocar Foto'),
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
              Center(child: CircularProgressIndicator(color: Color(0xFF1A237E))),
            ],
          ],
        ),
      ),
    );
  }
}
