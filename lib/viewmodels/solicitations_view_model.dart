import 'package:flutter/foundation.dart';
import '../models/solicitation.dart';
import '../repositories/solicitation_repository.dart';

class SolicitationsViewModel extends ChangeNotifier {
  final SolicitationRepository _repository;

  List<Solicitation> _solicitations = [];
  bool _isLoading = false;
  String? _error;

  List<Solicitation> get solicitations => _solicitations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  SolicitationsViewModel(this._repository);

  Future<void> loadSolicitations() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _solicitations = await _repository.fetchAll();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao carregar solicitações';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteSolicitation(String id) async {
    try {
      await _repository.delete(id);
      _solicitations.removeWhere((s) => s.id == id);
      notifyListeners();
    } catch (e) {
      _error = 'Erro ao excluir solicitação';
      notifyListeners();
    }
  }
}
