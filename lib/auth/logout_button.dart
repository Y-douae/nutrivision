import 'package:flutter/material.dart';

import 'auth_service.dart';

// Bouton de déconnexion avec confirmation (travail de Salma).
// N'apparaît que si la connexion par compte est active.
class LogoutButton extends StatelessWidget {
  const LogoutButton({super.key, this.color});

  final Color? color;

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService().logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AuthService.enabled) return const SizedBox.shrink();

    return IconButton(
      icon: const Icon(Icons.logout),
      color: color,
      tooltip: 'Se déconnecter',
      onPressed: () => _confirmLogout(context),
    );
  }
}
