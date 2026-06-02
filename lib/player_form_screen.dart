import 'package:flutter/material.dart';
import 'player_model.dart';

class PlayerFormScreen extends StatefulWidget {
  final Player? player;

  const PlayerFormScreen({super.key, this.player});

  @override
  State<PlayerFormScreen> createState() => _PlayerFormScreenState();
}

class _PlayerFormScreenState extends State<PlayerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late String _name;
  late String _position;
  late String _team;

  @override
  void initState() {
    super.initState();
    _name = widget.player?.name ?? '';
    _position = widget.player?.position ?? '';
    _team = widget.player?.team ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.player == null ? 'Novo Jogador' : 'Detalhes do Jogador'),
        actions: [
          if (widget.player != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: (value) => (value == null || value.isEmpty) ? 'Informe o nome' : null,
                onSaved: (value) => _name = value!,
              ),
              TextFormField(
                initialValue: _position,
                decoration: const InputDecoration(labelText: 'Posição'),
                validator: (value) => (value == null || value.isEmpty) ? 'Informe a posição' : null,
                onSaved: (value) => _position = value!,
              ),
              TextFormField(
                initialValue: _team,
                decoration: const InputDecoration(labelText: 'Time'),
                validator: (value) => (value == null || value.isEmpty) ? 'Informe o time' : null,
                onSaved: (value) => _team = value!,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                child: Text(widget.player == null ? 'Adicionar' : 'Salvar Alterações'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      Navigator.pop(
        context,
        Player(
          id: widget.player?.id,
          name: _name,
          position: _position,
          team: _team,
        ),
      );
    }
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: const Text('Deseja realmente excluir este jogador?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context, 'delete'); // Return delete signal
            },
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
