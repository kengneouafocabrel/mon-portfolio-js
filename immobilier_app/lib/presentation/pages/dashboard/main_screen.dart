// lib/presentation/pages/dashboard/main_screen.dart
import 'package:flutter/material.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/presentation/widgets/common/bottom_nav_bar.dart';
import 'package:immobilier_app/presentation/pages/dashboard/home_page.dart';
import 'package:immobilier_app/presentation/pages/biens/biens_page.dart';
import 'package:immobilier_app/presentation/pages/contrats/contrats_page.dart';
import 'package:immobilier_app/presentation/pages/paiements/paiements_page.dart';
import 'package:immobilier_app/presentation/pages/profile/profile_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0; // Index de l'onglet sélectionné

  // Liste des écrans correspondant aux onglets
  final List<Widget> _screens = [
    const HomePage(), // Accueil
    const BiensPage(), // Biens
    const ContratsPage(), // Contrats
    const PaiementsPage(), // Paiements
    const ProfilePage(), // Profil
  ];

  // Titres des onglets
  final List<String> _titles = [
    'Accueil',
    'Biens',
    'Contrats',
    'Paiements',
    'Profil',
  ];

  // Méthode pour changer d'onglet
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex], // Titre dynamique
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        actions: _selectedIndex == 0 // Actions spécifiques à l'accueil
            ? [
                IconButton(
                  icon: Icon(
                    Icons.notifications_none,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () {
                    // Navigation vers les notifications
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.search,
                    color: AppColors.textPrimary,
                  ),
                  onPressed: () {
                    // Ouverture de la recherche
                  },
                ),
              ]
            : null,
      ),
      body: _screens[_selectedIndex], // Affichage de l'écran sélectionné
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
      floatingActionButton: _selectedIndex == 1 // FAB spécifique aux biens
          ? FloatingActionButton(
              onPressed: () {
                // Navigation vers l'ajout d'un bien
              },
              backgroundColor: AppColors.primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }
}
