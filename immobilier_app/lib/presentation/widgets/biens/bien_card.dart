import 'package:flutter/material.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/data/models/bien_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BienCard extends StatelessWidget {
  final BienModel bien;
  final VoidCallback onTap;
  final bool showStatus;
  final bool showActions;

  const BienCard({
    super.key,
    required this.bien,
    required this.onTap,
    this.showStatus = true,
    this.showActions = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image du bien
            _buildImageSection(),
            // Informations du bien
            _buildInfoSection(),
            // Actions (si activé)
            if (showActions) _buildActionsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Stack(
      children: [
        // Image principale
        Container(
          height: 160,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            color: AppColors.gray100,
          ),
          child: bien.images.isNotEmpty
              ? ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: bien.images.first,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.gray100,
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.gray100,
                      child: const Icon(
                        Icons.home_work_outlined,
                        size: 48,
                        color: AppColors.gray400,
                      ),
                    ),
                  ),
                )
              : Center(
                  child: Icon(
                    Icons.home_work_outlined,
                    size: 48,
                    color: AppColors.gray400,
                  ),
                ),
        ),
        // Badge de statut
        if (showStatus) _buildStatusBadge(),
        // Indicateur d'images multiples
        if (bien.images.length > 1) _buildImageCountBadge(),
      ],
    );
  }

  Widget _buildStatusBadge() {
    Color statusColor;
    String statusText;

    switch (bien.status) {
      case 'available':
        statusColor = AppColors.success;
        statusText = 'Disponible';
        break;
      case 'occupied':
        statusColor = AppColors.primaryColor;
        statusText = 'Occupé';
        break;
      case 'maintenance':
        statusColor = AppColors.warning;
        statusText = 'Maintenance';
        break;
      default:
        statusColor = AppColors.gray400;
        statusText = bien.status;
    }

    return Positioned(
      top: 12,
      left: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: statusColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          statusText,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildImageCountBadge() {
    return Positioned(
      top: 12,
      right: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.photo_library,
              size: 12,
              color: Colors.white,
            ),
            const SizedBox(width: 4),
            Text(
              '${bien.images.length}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type et adresse
          Text(
            '${bien.type} • ${bien.city}',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          // Adresse complète
          Text(
            bien.address,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          // Caractéristiques
          Row(
            children: [
              _buildFeatureItem(
                icon: Icons.aspect_ratio,
                text: '${bien.surface.toStringAsFixed(0)} m²',
              ),
              const SizedBox(width: 16),
              _buildFeatureItem(
                icon: Icons.bed,
                text: '${bien.bedrooms} ch.',
              ),
              const SizedBox(width: 16),
              _buildFeatureItem(
                icon: Icons.bathtub,
                text: '${bien.bathrooms} sdb',
              ),
              const Spacer(),
              // Prix
              Text(
                '${bien.rentAmount.toStringAsFixed(0)}€/mois',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildActionsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.gray200,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Bouton d'édition
          _buildActionButton(
            icon: Icons.edit_outlined,
            label: 'Modifier',
            onTap: () {
              // TODO: Navigation vers l'édition
            },
          ),
          // Bouton de contrats
          _buildActionButton(
            icon: Icons.description_outlined,
            label: 'Contrats',
            onTap: () {
              // TODO: Navigation vers les contrats
            },
          ),
          // Bouton de paiements
          _buildActionButton(
            icon: Icons.payments_outlined,
            label: 'Paiements',
            onTap: () {
              // TODO: Navigation vers les paiements
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            Icon(
              icon,
              size: 20,
              color: AppColors.primaryColor,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
