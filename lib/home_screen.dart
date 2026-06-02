import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'player_model.dart';
import 'player_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Player> _players = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshPlayers();
  }

  Future<void> _refreshPlayers() async {
    setState(() => _isLoading = true);
    try {
      final data = await _dbHelper.getPlayers();
      setState(() {
        _players = data;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching players: $e');
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao carregar dados: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerenciador de Jogadores'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _players.isEmpty
              ? const Center(child: Text('Nenhum jogador cadastrado.'))
              : ListView.builder(
                  itemCount: _players.length,
                  itemBuilder: (context, index) {
                    final player = _players[index];
                    return ListTile(
                      title: Text(player.name),
                      subtitle: Text('${player.position} - ${player.team}'),
                      onTap: () => _navigateToForm(player: player),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _navigateToForm({Player? player}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlayerFormScreen(player: player),
      ),
    );

    if (result != null) {
      if (result == 'delete' && player != null) {
        await _dbHelper.deletePlayer(player.id!);
      } else if (result is Player) {
        if (player == null) {
          await _dbHelper.insertPlayer(result);
        } else {
          await _dbHelper.updatePlayer(result);
        }
      }
      _refreshPlayers();
    }
  }
}
