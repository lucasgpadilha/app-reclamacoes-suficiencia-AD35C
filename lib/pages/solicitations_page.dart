import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../routes.dart';
import '../repositories/solicitation_repository.dart';
import '../viewmodels/solicitations_view_model.dart';
import '../widgets/solicitation_card.dart';

class SolicitationsPage extends StatefulWidget {
  const SolicitationsPage({super.key});

  @override
  State<SolicitationsPage> createState() => _SolicitationsPageState();
}

class _SolicitationsPageState extends State<SolicitationsPage> {
  late SolicitationsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SolicitationsViewModel(SolicitationRepository());
    _viewModel.loadSolicitations();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xFF1A237E),
        foregroundColor: Colors.white,
        title: Text(
          'Solicitações Públicas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () async {
              await context.push(Routes.newSolicitation);
              // recarrega a lista quando volta
              _viewModel.loadSolicitations();
            },
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (!context.mounted) return;
              context.go(Routes.login);
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: Color(0xFF1A237E),
              ),
            );
          }

          if (_viewModel.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
                  SizedBox(height: 16),
                  Text(
                    _viewModel.error!,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                  ),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _viewModel.loadSolicitations(),
                    child: Text('Tentar novamente'),
                  ),
                ],
              ),
            );
          }

          if (_viewModel.solicitations.isEmpty) {
            return _buildEmptyState();
          }

          return _buildList();
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inbox_rounded,
            size: 64,
            color: Colors.grey.shade300,
          ),
          SizedBox(height: 16),
          Text(
            'Ainda não há solicitações realizadas',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Toque no + para criar a primeira',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    return RefreshIndicator(
      onRefresh: () => _viewModel.loadSolicitations(),
      color: Color(0xFF1A237E),
      child: ListView.builder(
        padding: EdgeInsets.symmetric(vertical: 8),
        itemCount: _viewModel.solicitations.length,
        itemBuilder: (context, index) {
          final solicitation = _viewModel.solicitations[index];
          return SolicitationCard(
            solicitation: solicitation,
            onTap: () async {
              await context.push(
                Routes.solicitationDetail,
                extra: solicitation.id,
              );
              _viewModel.loadSolicitations();
            },
          );
        },
      ),
    );
  }
}
