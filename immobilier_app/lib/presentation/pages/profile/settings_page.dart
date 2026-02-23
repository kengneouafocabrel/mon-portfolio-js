import 'package:flutter/material.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/presentation/providers/theme_provider.dart';
import 'package:immobilier_app/presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _pushNotifications = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        backgroundColor: AppColors.primary,
      ),
      body: ListView(
        children: [
          // App Settings Section
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Paramètres de l\'application',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),

          // Theme setting
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return SwitchListTile(
                title: const Text('Mode sombre'),
                subtitle: const Text('Activer le thème sombre'),
                secondary:
                    const Icon(Icons.dark_mode, color: AppColors.primary),
                value: themeProvider.themeMode == ThemeMode.dark,
                onChanged: (value) {
                  themeProvider.toggleTheme();
                },
                activeColor: AppColors.primary,
              );
            },
          ),

          const Divider(),

          // Notifications Section
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Notifications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),

          SwitchListTile(
            title: const Text('Notifications'),
            subtitle: const Text('Activer toutes les notifications'),
            secondary:
                const Icon(Icons.notifications, color: AppColors.primary),
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
                if (!value) {
                  _emailNotifications = false;
                  _pushNotifications = false;
                }
              });
            },
            activeColor: AppColors.primary,
          ),

          SwitchListTile(
            title: const Text('Notifications par email'),
            subtitle: const Text('Recevoir des notifications par email'),
            secondary: const Icon(Icons.email, color: AppColors.primary),
            value: _emailNotifications,
            onChanged: _notificationsEnabled
                ? (value) {
                    setState(() => _emailNotifications = value);
                  }
                : null,
            activeColor: AppColors.primary,
          ),

          SwitchListTile(
            title: const Text('Notifications push'),
            subtitle: const Text('Recevoir des notifications push'),
            secondary:
                const Icon(Icons.phone_android, color: AppColors.primary),
            value: _pushNotifications,
            onChanged: _notificationsEnabled
                ? (value) {
                    setState(() => _pushNotifications = value);
                  }
                : null,
            activeColor: AppColors.primary,
          ),

          const Divider(),

          // Account Section
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Compte',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.lock, color: AppColors.primary),
            title: const Text('Changer le mot de passe'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Navigate to change password page
            },
          ),

          ListTile(
            leading: const Icon(Icons.security, color: AppColors.primary),
            title: const Text('Sécurité et confidentialité'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Navigate to security settings
            },
          ),

          const Divider(),

          // Support Section
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Support',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),

          ListTile(
            leading: const Icon(Icons.help, color: AppColors.primary),
            title: const Text('Centre d\'aide'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Navigate to help center
            },
          ),

          ListTile(
            leading: const Icon(Icons.info, color: AppColors.primary),
            title: const Text('À propos'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // TODO: Show about dialog
              showAboutDialog(
                context: context,
                applicationName: 'Immobilier Pro',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.home, size: 48),
              );
            },
          ),

          const Divider(),

          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              'Déconnexion',
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Déconnexion'),
                  content:
                      const Text('Voulez-vous vraiment vous déconnecter ?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Annuler'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        context.read<AuthProvider>().logout();
                      },
                      child: const Text(
                        'Déconnecter',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
