import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:immobilier_app/core/constants/colors.dart';
import 'package:immobilier_app/core/utils/validators.dart';
import 'package:immobilier_app/data/models/bien_model.dart';
import 'package:immobilier_app/presentation/providers/bien_provider.dart';
import 'package:immobilier_app/presentation/widgets/common/error_view.dart';
import 'package:immobilier_app/presentation/widgets/common/loading_indicator.dart';
import 'package:immobilier_app/presentation/widgets/custom/custom_button.dart';
import 'package:immobilier_app/presentation/widgets/custom/custom_textfield.dart';
import 'package:provider/provider.dart';

class EditBienPage extends StatefulWidget {
  final String bienId;

  const EditBienPage({super.key, required this.bienId});

  @override
  State<EditBienPage> createState() => _EditBienPageState();
}

class _EditBienPageState extends State<EditBienPage> {
  final _formKey = GlobalKey<FormState>();
  final _referenceController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _surfaceController = TextEditingController();
  final _roomsController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _bathroomsController = TextEditingController();
  final _rentAmountController = TextEditingController();
  final _chargesAmountController = TextEditingController();
  final _securityDepositController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedType = 'Appartement';
  String _selectedStatus = 'available';
  DateTime? _availabilityDate;
  final List<String> _selectedFeatures = [];
  final List<XFile> _selectedImages = [];

  bool _isInitialized = false;

  final List<String> _bienTypes = [
    'Appartement',
    'Maison',
    'Studio',
    'Villa',
    'Loft',
    'Duplex',
    'Triplex',
  ];

  final List<String> _availableFeatures = [
    'Ascenseur',
    'Balcon',
    'Parking',
    'Cave',
    'Jardin',
    'Terrasse',
    'Climatisation',
    'Chauffage',
    'Meublé',
    'Internet',
    'Sécurité',
    'Piscine',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBienData();
    });
  }

  @override
  void dispose() {
    _referenceController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _postalCodeController.dispose();
    _surfaceController.dispose();
    _roomsController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _rentAmountController.dispose();
    _chargesAmountController.dispose();
    _securityDepositController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadBienData() async {
    final provider = context.read<BienProvider>();
    final bien = provider.getBienById(widget.bienId);

    if (bien != null && !_isInitialized) {
      setState(() {
        _referenceController.text = bien.reference;
        _addressController.text = bien.address;
        _cityController.text = bien.city;
        _postalCodeController.text = bien.postalCode;
        _surfaceController.text = bien.surface.toString();
        _roomsController.text = bien.rooms.toString();
        _bedroomsController.text = bien.bedrooms.toString();
        _bathroomsController.text = bien.bathrooms.toString();
        _rentAmountController.text = bien.rentAmount.toString();
        _chargesAmountController.text = bien.chargesAmount.toString();
        _securityDepositController.text = bien.securityDeposit.toString();
        _descriptionController.text = bien.description ?? '';
        _selectedType = bien.type;
        _selectedStatus = bien.status;
        _availabilityDate = bien.availabilityDate;
        _selectedFeatures.addAll(bien.features);
        _isInitialized = true;
      });
    }
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile> images = await picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images);
      });
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _availabilityDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        _availabilityDate = picked;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<BienProvider>();
    final currentBien = provider.getBienById(widget.bienId);

    if (currentBien == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bien non trouvé'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Créer un nouveau BienModel avec les données mises à jour
    final updatedBien = BienModel(
      bienId: currentBien.bienId,
      ownerId: currentBien.ownerId,
      reference: _referenceController.text.trim(),
      type: _selectedType,
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
      postalCode: _postalCodeController.text.trim(),
      country: 'France',
      surface: double.parse(_surfaceController.text),
      rooms: int.parse(_roomsController.text),
      bedrooms: int.parse(_bedroomsController.text),
      bathrooms: int.parse(_bathroomsController.text),
      rentAmount: double.parse(_rentAmountController.text),
      chargesAmount: double.parse(_chargesAmountController.text),
      securityDeposit: double.parse(_securityDepositController.text),
      description: _descriptionController.text.trim(),
      features: _selectedFeatures,
      images: currentBien.images, // Garder les images existantes
      status: _selectedStatus,
      availabilityDate: _availabilityDate,
      createdAt: currentBien.createdAt,
      updatedAt: DateTime.now(),
    );

    final success = await provider.updateBien(updatedBien);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bien modifié avec succès'),
          backgroundColor: Colors.green,
        ),
      );
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Erreur lors de la modification'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier le bien'),
        backgroundColor: AppColors.primary,
      ),
      body: Consumer<BienProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && !_isInitialized) {
            return const LoadingIndicator();
          }

          if (provider.error != null && !_isInitialized) {
            return ErrorView(
              message: provider.error!,
              onRetry: _loadBienData,
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Reference
                  CustomTextField(
                    controller: _referenceController,
                    hintText: 'Référence',
                    prefixIcon: Icons.tag,
                    validator: Validators.required,
                  ),
                  const SizedBox(height: 16),

                  // Type
                  DropdownButtonFormField<String>(
                    value: _selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Type de bien',
                      prefixIcon: Icon(Icons.home),
                      border: OutlineInputBorder(),
                    ),
                    items: _bienTypes.map((type) {
                      return DropdownMenuItem(value: type, child: Text(type));
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedType = value!);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Address
                  CustomTextField(
                    controller: _addressController,
                    hintText: 'Adresse',
                    prefixIcon: Icons.location_on,
                    validator: Validators.required,
                  ),
                  const SizedBox(height: 16),

                  // City & Postal Code
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: CustomTextField(
                          controller: _cityController,
                          hintText: 'Ville',
                          prefixIcon: Icons.location_city,
                          validator: Validators.required,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _postalCodeController,
                          hintText: 'Code postal',
                          keyboardType: TextInputType.number,
                          validator: Validators.required,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Surface
                  CustomTextField(
                    controller: _surfaceController,
                    hintText: 'Surface (m²)',
                    prefixIcon: Icons.square_foot,
                    keyboardType: TextInputType.number,
                    validator: Validators.required,
                  ),
                  const SizedBox(height: 16),

                  // Rooms info
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _roomsController,
                          hintText: 'Pièces',
                          keyboardType: TextInputType.number,
                          validator: Validators.required,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _bedroomsController,
                          hintText: 'Chambres',
                          keyboardType: TextInputType.number,
                          validator: Validators.required,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          controller: _bathroomsController,
                          hintText: 'SdB',
                          keyboardType: TextInputType.number,
                          validator: Validators.required,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Financial info
                  CustomTextField(
                    controller: _rentAmountController,
                    hintText: 'Loyer mensuel (€)',
                    prefixIcon: Icons.euro,
                    keyboardType: TextInputType.number,
                    validator: Validators.required,
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _chargesAmountController,
                    hintText: 'Charges (€)',
                    prefixIcon: Icons.euro,
                    keyboardType: TextInputType.number,
                    validator: Validators.required,
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _securityDepositController,
                    hintText: 'Dépôt de garantie (€)',
                    prefixIcon: Icons.euro,
                    keyboardType: TextInputType.number,
                    validator: Validators.required,
                  ),
                  const SizedBox(height: 16),

                  // Status
                  DropdownButtonFormField<String>(
                    value: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Statut',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'available', child: Text('Disponible')),
                      DropdownMenuItem(value: 'rented', child: Text('Loué')),
                      DropdownMenuItem(
                          value: 'unavailable', child: Text('Indisponible')),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedStatus = value!);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Availability date
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: Text(
                      _availabilityDate != null
                          ? 'Disponible le ${_availabilityDate!.day}/${_availabilityDate!.month}/${_availabilityDate!.year}'
                          : 'Date de disponibilité (optionnel)',
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: _selectDate,
                  ),
                  const SizedBox(height: 16),

                  // Description
                  CustomTextField(
                    controller: _descriptionController,
                    hintText: 'Description',
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),

                  // Features
                  Text(
                    'Équipements',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _availableFeatures.map((feature) {
                      final isSelected = _selectedFeatures.contains(feature);
                      return FilterChip(
                        label: Text(feature),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedFeatures.add(feature);
                            } else {
                              _selectedFeatures.remove(feature);
                            }
                          });
                        },
                        selectedColor: AppColors.primary.withOpacity(0.3),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // New Images
                  Text(
                    'Ajouter des photos',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  if (_selectedImages.isNotEmpty)
                    SizedBox(
                      height: 100,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _selectedImages.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    _selectedImages[index].path,
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 100,
                                      height: 100,
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.image),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedImages.removeAt(index);
                                      });
                                    },
                                    child: const CircleAvatar(
                                      radius: 12,
                                      backgroundColor: Colors.red,
                                      child: Icon(Icons.close,
                                          size: 16, color: Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _pickImages,
                    icon: const Icon(Icons.add_photo_alternate),
                    label: const Text('Ajouter des photos'),
                  ),
                  const SizedBox(height: 24),

                  // Submit button
                  CustomButton(
                    text: 'Modifier le bien',
                    onPressed: _handleSubmit,
                    isLoading: provider.isLoading,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
