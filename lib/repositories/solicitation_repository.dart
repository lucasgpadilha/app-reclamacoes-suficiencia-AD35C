import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/solicitation.dart';

class SolicitationRepository {
  final _supabase = Supabase.instance.client;

  // busca todas as solicitações
  Future<List<Solicitation>> fetchAll() async {
    final data = await _supabase
        .from('solicitations')
        .select()
        .order('created_at');

    return (data as List).map((e) => Solicitation.fromMap(e)).toList();
  }

  // cria nova solicitação
  Future<void> create(Solicitation solicitation) async {
    await _supabase
        .from('solicitations')
        .insert(solicitation.toMap());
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
}
