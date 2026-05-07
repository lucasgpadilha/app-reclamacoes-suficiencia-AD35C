import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/solicitation.dart';
import '../models/comment.dart';

class SolicitationRepository {
  final _supabase = Supabase.instance.client;

  // busca todas as solicitações
  Future<List<Solicitation>> fetchAll() async {
    final data = await _supabase
        .from('solicitations')
        .select()
        .order('created_at', ascending: false);

    return (data as List).map((e) => Solicitation.fromMap(e)).toList();
  }

  // busca uma solicitação pelo id
  Future<Solicitation?> fetchById(String id) async {
    final data = await _supabase
        .from('solicitations')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (data == null) return null;
    return Solicitation.fromMap(data);
  }

  // cria nova solicitação
  Future<void> create(Solicitation solicitation) async {
    await _supabase
        .from('solicitations')
        .insert(solicitation.toMap());
  }

  // atualiza solicitação existente
  Future<void> update(String id, Map<String, dynamic> fields) async {
    await _supabase
        .from('solicitations')
        .update(fields)
        .eq('id', id);
  }

  // exclui solicitação
  Future<void> delete(String id) async {
    await _supabase
        .from('solicitations')
        .delete()
        .eq('id', id);
  }

  // upload de foto para o storage
  Future<String> uploadPhoto(String userId, File file) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final path = '$userId/$fileName';

    await _supabase.storage
        .from('solicitation-photos')
        .upload(path, file);

    final url = _supabase.storage
        .from('solicitation-photos')
        .getPublicUrl(path);

    return url;
  }

  // --- Comentários ---

  Future<List<Comment>> fetchComments(String solicitationId) async {
    final data = await _supabase
        .from('comments')
        .select()
        .eq('solicitation_id', solicitationId)
        .order('created_at');

    return (data as List).map((e) => Comment.fromMap(e)).toList();
  }

  Future<void> addComment(Comment comment) async {
    await _supabase
        .from('comments')
        .insert(comment.toMap());
  }

  Future<void> deleteComment(String id) async {
    await _supabase
        .from('comments')
        .delete()
        .eq('id', id);
  }
}
