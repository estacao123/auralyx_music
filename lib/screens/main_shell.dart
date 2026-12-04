import 'package:flutter/material.dart';
import '../components/auralyx_bottom_nav.dart';
import '../components/mini_player.dart';
import '../models/player_state.dart';
import '../services/catalog.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

/// Casca com as 4 abas (Home / Search / Library / Profile).
class MainShell extends StatefulWidget {
  final PlayerState player;
  final VoidCallback onLogout;

  const MainShell({super.key, required this.player, required this.onLogout});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    Catalog.instance.loadTrending();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(player: widget.player),
          SearchScreen(player: widget.player),
          LibraryScreen(player: widget.player),
          ProfileScreen(player: widget.player, onLogout: widget.onLogout),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MiniPlayer(player: widget.player),
          AuralyxBottomNav(
            currentIndex: _tab,
            onTap: (i) => setState(() => _tab = i),
          ),
        ],
      ),
    );
  }
}
