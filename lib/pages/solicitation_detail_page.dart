import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/solicitation.dart';
import '../models/comment.dart';
import '../repositories/solicitation_repository.dart';
import '../routes.dart';

class SolicitationDetailPage extends StatefulWidget {
  final String solicitationId;
  const SolicitationDetailPage({super.key, required this.solicitationId});

  @override
  State<SolicitationDetailPage> createState() => _SolicitationDetailPageState();
}

class _SolicitationDetailPageState extends State<SolicitationDetailPage> {
  final _repository = SolicitationRepository();

  Solicitation? _solicitation;
  List<Comment> _comments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final solicitation = await _repository.fetchById(widget.solicitationId);
      final comments = await _repository.fetchComments(widget.solicitationId);
      if (!mounted) return;
      setState(() {
        _solicitation = solicitation;
        _comments = comments;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  bool get _isOwner {
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null || _solicitation == null) return false;
    return currentUser.id == _solicitation!.userId;
  }

  void _showNewCommentDialog() {
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Novo Comentário',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
        ),
        content: TextField(
          controller: commentController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Escreva seu comentário...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              final text = commentController.text.trim();
              if (text.isEmpty) return;

              Navigator.of(ctx).pop();
              await _salvarComentario(text);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1A237E),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Future<void> _salvarComentario(String text) async {
    final user = Supabase.instance.client.auth.currentUser!;
    final userName = user.userMetadata?['nome'] ?? user.email ?? 'Anônimo';

    final comment = Comment(
      id: '',
      solicitationId: widget.solicitationId,
      userId: user.id,
      userName: userName,
      text: text,
      createdAt: DateTime.now(),
    );

    try {
      await _repository.addComment(comment);
      _loadData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar comentário'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          margin: EdgeInsets.all(16),
        ),
      );
    }
  }

  void _confirmarExclusao() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Excluir solicitação?',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A237E)),
        ),
        content: Text('Essa ação não pode ser desfeita.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              // verificacao extra de ownership
              if (!_isOwner) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Você não pode excluir essa solicitação'),
                    backgroundColor: Colors.red.shade700,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    margin: EdgeInsets.all(16),
                  ),
                );
                return;
              }
              try {
                await _repository.delete(widget.solicitationId);
                if (!mounted) return;
                context.pop();
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Erro ao excluir: ${e.toString()}'),
                    backgroundColor: Colors.red.shade700,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    margin: EdgeInsets.all(16),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('Excluir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF1A237E)),
        ),
      );
    }

    if (_solicitation == null) {
      return Scaffold(
        body: Center(child: Text('Solicitação não encontrada')),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfo(),
                    SizedBox(height: 20),
                    if (_solicitation!.photoUrl != null) _buildFoto(),
                    SizedBox(height: 20),
                    _buildLocalizacao(),
                    SizedBox(height: 24),
                    _buildComentarios(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showNewCommentDialog,
        backgroundColor: Color(0xFF1A237E),
        child: Icon(Icons.comment, color: Colors.white),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          Spacer(),
          if (_isOwner) ...[
            IconButton(
              icon: Icon(Icons.edit, color: Color(0xFF1A237E)),
              onPressed: () async {
                final edited = await context.push(
                  Routes.editSolicitation,
                  extra: _solicitation,
                );
                if (edited == true) _loadData();
              },
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red.shade700),
              onPressed: _confirmarExclusao,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfo() {
    final s = _solicitation!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A237E),
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.person_outline, size: 16, color: Colors.grey.shade600),
            SizedBox(width: 4),
            Text(
              s.userName,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            SizedBox(width: 16),
            Icon(Icons.calendar_today, size: 16, color: Colors.grey.shade600),
            SizedBox(width: 4),
            Text(
              '${s.createdAt.day.toString().padLeft(2, '0')}/${s.createdAt.month.toString().padLeft(2, '0')}/${s.createdAt.year}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
          ],
        ),
        SizedBox(height: 16),
        Text(
          s.description,
          style: TextStyle(fontSize: 16, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildFoto() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Foto',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A237E),
          ),
        ),
        SizedBox(height: 8),
        GestureDetector(
          onTap: () => _abrirFotoFullscreen(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              _solicitation!.photoUrl!,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => Container(
                height: 200,
                color: Colors.grey.shade200,
                child: Center(
                  child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _abrirFotoFullscreen() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Image.network(
                  _solicitation!.photoUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stack) => Center(
                    child: Icon(Icons.broken_image, size: 48, color: Colors.white),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 16,
              child: IconButton(
                icon: Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocalizacao() {
    final s = _solicitation!;
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.location_on, color: Color(0xFF1A237E)),
          SizedBox(width: 8),
          Text(
            'Lat: ${s.latitude.toStringAsFixed(4)}, Lng: ${s.longitude.toStringAsFixed(4)}',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }

  Widget _buildComentarios() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comentários (${_comments.length})',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A237E),
          ),
        ),
        SizedBox(height: 12),
        if (_comments.isEmpty)
          Text(
            'Nenhum comentário ainda',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          )
        else
          ...List.generate(_comments.length, (index) {
            final comment = _comments[index];
            return Container(
              margin: EdgeInsets.only(bottom: 10),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        comment.userName,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A237E),
                          fontSize: 14,
                        ),
                      ),
                      Spacer(),
                      Text(
                        '${comment.createdAt.day}/${comment.createdAt.month}/${comment.createdAt.year}',
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    comment.text,
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
