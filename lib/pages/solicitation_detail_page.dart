import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/solicitation.dart';
import '../models/comment.dart';
import '../repositories/solicitation_repository.dart';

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
        ClipRRect(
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
      ],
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
