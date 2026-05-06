import 'package:flutter/material.dart';

class SolicitationsPage extends StatelessWidget {
  const SolicitationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Solicitações'),
      ),
      body: Center(
        child: Text('Lista de solicitações'),
      ),
    );
  }
}
