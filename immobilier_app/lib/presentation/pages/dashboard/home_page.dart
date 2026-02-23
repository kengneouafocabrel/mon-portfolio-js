import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/core/constants/routes.dart';
import 'package:immobilier_app/data/models/user_model.dart';
import 'package:immobilier_app/presentation/widgets/common/loading_indicator.dart';
import 'package:immobilier_app/presentation/widgets/dashboard/stats_card.dart';
import 'package:immobilier_app/presentation/widgets/dashboard/quick_actions.dart';
import 'package:immobilier_app/presentation/widgets/dashboard/recent_payments.dart';
import 'package:immobilier_app/presentation/widgets/dashboard/upcoming_contrats.dart';
import 'package:immobilier_app/presentation/providers/auth_provider.dart';
import 'package:immobilier_app/presentation/providers/bien_provider.dart';
import 'package:immobilier_app/presentation/providers/contrat_provider.dart';
import 'package:immobilier_app/presentation/providers/paiement_provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late AuthProvider _authProvider;
  late BienProvider _bienProvider;
  late ContratProvider _contratProvider;
  late PaiementProvider _paiementProvider;

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await Future.wait([
      _bienProvider.loadBiens(),
      _contratProvider.loadContrats(),
      _paiementProvider.loadPaiements(),
    ]);

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    _authProvider = Provider.of<AuthProvider>(context);
    _bienProvider = Provider.of<BienProvider>(context);
    _contratProvider = Provider.of<ContratProvider>(context);
    _paiementProvider = Provider.of<PaiementProvider>(context);

    final user = _authProvider.currentUser;
    final isOwner = user?.isOwner ?? false;

    if (_isLoading) {
      return const Center(child: LoadingIndicator());
    }

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            _buildWelcomeSection(user),
            const SizedBox(height: 24),

            // Quick Stats
            _buildStatsSection(),
            const SizedBox(height: 24),

            // Quick Actions
            const QuickActions(),
            const SizedBox(height: 24),

            // Recent Payments
            const RecentPayments(),
            const SizedBox(height: 24),

            // Upcoming Contrats
            const UpcomingContrats(),
            const SizedBox(height: 24),

            // Quick Links
            _buildQuickLinks(isOwner),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(UserModel? user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primaryColor,
            child: Icon(
              Icons.person,
              size: 30,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bonjour, ${user?.firstName ?? 'Utilisateur'} !',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.isOwner ?? false
                      ? 'Gérez vos biens et contrats'
                      : 'Consultez vos contrats et paiements',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.notifications_none,
              color: AppColors.textPrimary,
              size: 28,
            ),
            onPressed: () {
              Navigator.pushNamed(context, AppRoutes.notifications);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.2,
      children: [
        StatsCard(
          title: 'Biens',
          value: _bienProvider.biens.length.toString(),
          icon: Icons.home_work,
          color: AppColors.primaryColor,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.biens);
          },
        ),
        StatsCard(
          title: 'Contrats actifs',
          value: _contratProvider.activeContrats.length.toString(),
          icon: Icons.description,
          color: AppColors.success,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.contrats);
          },
        ),
        StatsCard(
          title: 'Paiements en attente',
          value: '${_paiementProvider.pendingPaiements.length}',
          icon: Icons.payment,
          color: AppColors.warning,
          onTap: () {
            Navigator.pushNamed(context, AppRoutes.paiements);
          },
        ),
        StatsCard(
          title: 'Revenus ce mois',
          value:
              '${_paiementProvider.currentMonthRevenue.toStringAsFixed(2)} €',
          icon: Icons.trending_up,
          color: AppColors.secondaryColor,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildQuickLinks(bool isOwner) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Accès rapide',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildQuickLink(
              icon: Icons.document_scanner,
              label: 'Documents',
              color: AppColors.info,
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.documents);
              },
            ),
            _buildQuickLink(
              icon: Icons.calendar_today,
              label: 'Calendrier',
              color: AppColors.secondaryColor,
              onTap: () {},
            ),
            if (isOwner)
              _buildQuickLink(
                icon: Icons.add_circle,
                label: 'Nouveau bien',
                color: AppColors.primaryColor,
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.addBien);
                },
              ),
            _buildQuickLink(
              icon: Icons.help_outline,
              label: 'Aide',
              color: AppColors.gray600,
              onTap: () {},
            ),
            _buildQuickLink(
              icon: Icons.settings,
              label: 'Paramètres',
              color: AppColors.gray600,
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.settings);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickLink({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refreshData() async {
    setState(() {
      _isLoading = true;
    });

    await Future.wait([
      _bienProvider.refreshBiens(),
      _contratProvider.refreshContrats(),
      _paiementProvider.refreshPaiements(),
    ]);

    setState(() {
      _isLoading = false;
    });
  }
}
