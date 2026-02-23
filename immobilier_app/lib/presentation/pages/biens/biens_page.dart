import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/core/constants/routes.dart';
import 'package:immobilier_app/presentation/widgets/common/loading_indicator.dart';
import 'package:immobilier_app/presentation/widgets/common/empty_state.dart';
import 'package:immobilier_app/presentation/widgets/biens/bien_card.dart';
import 'package:immobilier_app/presentation/widgets/common/search_bar.dart';
import 'package:immobilier_app/presentation/providers/bien_provider.dart';
import 'package:immobilier_app/presentation/providers/auth_provider.dart';

class BiensPage extends StatefulWidget {
  const BiensPage({super.key});

  @override
  _BiensPageState createState() => _BiensPageState();
}

class _BiensPageState extends State<BiensPage> {
  final TextEditingController _searchController = TextEditingController();
  late BienProvider _bienProvider;
  late AuthProvider _authProvider;
  bool _isLoading = false;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    setState(() {
      _isLoading = true;
    });

    await _bienProvider.loadBiens();

    setState(() {
      _isLoading = false;
    });
  }

  void _onSearch(String query) {
    _bienProvider.searchBiens(query);
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _filter = filter;
    });
    _bienProvider.filterBiens(filter);
  }

  @override
  Widget build(BuildContext context) {
    _bienProvider = Provider.of<BienProvider>(context);
    _authProvider = Provider.of<AuthProvider>(context);

    final filteredBiens = _bienProvider.filteredBiens;
    final isOwner = _authProvider.currentUser?.isOwner ?? false;

    return Scaffold(
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),
            child: CustomSearchBar(
              controller: _searchController,
              onSearch: _onSearch,
              hintText: 'Rechercher un bien...',
            ),
          ),

          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Tous'),
                    selected: _filter == 'all',
                    onSelected: (_) => _onFilterChanged('all'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Disponibles'),
                    selected: _filter == 'available',
                    onSelected: (_) => _onFilterChanged('available'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Occupés'),
                    selected: _filter == 'occupied',
                    onSelected: (_) => _onFilterChanged('occupied'),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('En maintenance'),
                    selected: _filter == 'maintenance',
                    onSelected: (_) => _onFilterChanged('maintenance'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Biens List
          Expanded(
            child: _isLoading
                ? const Center(child: LoadingIndicator())
                : filteredBiens.isEmpty
                    ? EmptyState(
                        icon: Icons.home_work,
                        message: _searchController.text.isNotEmpty
                            ? 'Aucun bien ne correspond à votre recherche'
                            : 'Commencez par ajouter votre premier bien',
                      )
                    : RefreshIndicator(
                        onRefresh: () => _bienProvider.refreshBiens(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredBiens.length,
                          itemBuilder: (context, index) {
                            final bien = filteredBiens[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: BienCard(
                                bien: bien,
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.bienDetail,
                                    arguments: bien.bienId,
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: isOwner
          ? FloatingActionButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.addBien);
              },
              backgroundColor: AppColors.primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
