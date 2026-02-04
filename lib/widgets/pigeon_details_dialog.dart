import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../models/pigeon.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';
import '../utils/image_provider_helper.dart';

class PigeonDetailsDialog extends StatefulWidget {
  final Pigeon pigeon;
  final bool isEditing;
  final VoidCallback? onUpdated;

  const PigeonDetailsDialog({
    super.key,
    required this.pigeon,
    this.isEditing = false,
    this.onUpdated,
  });

  @override
  State<PigeonDetailsDialog> createState() => _PigeonDetailsDialogState();
}

class _PigeonDetailsDialogState extends State<PigeonDetailsDialog> {
  late TextEditingController _nameController;
  late TextEditingController _colorCustomController;
  late TextEditingController _breedCustomController;
  late TextEditingController _notesController;
  late String _selectedGender;
  late String _selectedLifeStatus;
  late int _selectedRingYear;
  late String _selectedColor;
  late String _selectedBreed;
  late DateTime? _selectedDate;
  String? _imagePath;

  static const List<String> _genderOptions = [
    'Mâle',
    'Femelle',
    'Jeune (sexe inconnu)',
  ];

  static const List<String> _lifeStatusOptions = [
    'Vivant',
    'Mort',
    'Vendu',
    'Perdu',
  ];

  static const List<String> _colorOptions = [
    'Bleu',
    'Bleu barré',
    'Bleu écaillé',
    'Bleu écaillé barré',
    'Bleu noir',
    'Bleu argenté',
    'Rouge',
    'Rouge cendré',
    'Rouge cendré barré',
    'Rouge cendré écaillé',
    'Jaune',
    'Chocolat',
    'Noir',
    'Blanc',
    'Gris',
    'Grison',
    'Cendré',
    'Cendré barré',
    'Cendré écaillé',
    'Écaillé',
    'Écaillé barré',
    'Pied',
    'Panaché',
    'Indigo',
    'Opale',
    'Andalou',
    'Sooty',
    'Autre...',
  ];

  static const List<String> _breedOptions = [
    'Voyageur Belge',
    'Boulant',
    'Culbutant',
    'Mondain',
    'Fantail',
    'Texan',
    'King',
    'Carneau',
    'Strasser',
    'Homing',
    'Show Racer',
    'Lahore',
    'Modène',
    'Autre...',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.pigeon.name ?? '');
    _colorCustomController = TextEditingController(text: widget.pigeon.color);
    _breedCustomController = TextEditingController(text: widget.pigeon.breed);
    _notesController = TextEditingController(text: widget.pigeon.notes ?? '');
    _selectedGender = widget.pigeon.gender;
    _selectedLifeStatus = widget.pigeon.lifeStatus;
    _selectedRingYear = widget.pigeon.ringYear;
    _selectedColor = _colorOptions.contains(widget.pigeon.color)
        ? widget.pigeon.color
        : 'Autre...';
    _selectedBreed = _breedOptions.contains(widget.pigeon.breed)
        ? widget.pigeon.breed
        : 'Autre...';
    _selectedDate = widget.pigeon.birthDate;
    _imagePath = widget.pigeon.imagePath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _colorCustomController.dispose();
    _breedCustomController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    widget.isEditing ? 'Modifier le pigeon' : 'Détails du pigeon',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (!widget.isEditing)
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.pop(context);
                        showDialog(
                          context: context,
                          builder: (context) => PigeonDetailsDialog(
                            pigeon: widget.pigeon,
                            isEditing: true,
                            onUpdated: widget.onUpdated,
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!widget.isEditing) ...[
                        _buildDetailRow('Numéro de bague', widget.pigeon.ringNumber),
                        _buildDetailRow('Année de bague', widget.pigeon.ringYear.toString()),
                        _buildDetailRow('Nom', widget.pigeon.name ?? '—'),
                        const SizedBox(height: 8),
                        Center(
                          child: CircleAvatar(
                            radius: 44,
                            backgroundColor: AppColors.navy.withOpacity(0.08),
                            backgroundImage: imageProviderFromPath(widget.pigeon.imagePath),
                            child: widget.pigeon.imagePath == null
                                ? const Icon(Icons.photo_camera)
                                : null,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildDetailRow('Sexe', widget.pigeon.gender),
                        _buildDetailRow(
                          'Date de naissance',
                          widget.pigeon.birthDate == null
                              ? 'Non renseignée'
                              : DateFormat('dd/MM/yyyy').format(widget.pigeon.birthDate!),
                        ),
                        _buildDetailRow(
                          'Âge',
                          widget.pigeon.age == null ? '—' : '${widget.pigeon.age} ans',
                        ),
                        _buildDetailRow('Couleur', widget.pigeon.color),
                        _buildDetailRow('Race', widget.pigeon.breed),
                        _buildDetailRow('Statut', widget.pigeon.lifeStatus),
                        if (widget.pigeon.notes != null && widget.pigeon.notes!.isNotEmpty)
                          _buildDetailRow('Notes', widget.pigeon.notes!),
                      ] else ...[
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Nom',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.transparent,
                            backgroundImage: imageProviderFromPath(_imagePath),
                            child: _imagePath == null
                                ? const Icon(Icons.photo_camera)
                                : null,
                          ),
                          title: const Text('Photo'),
                          subtitle: Text(
                            _imagePath == null ? 'Aucune photo' : 'Photo sélectionnée',
                          ),
                          trailing: Wrap(
                            spacing: 8,
                            children: [
                              IconButton(
                                tooltip: 'Choisir',
                                onPressed: _pickPhoto,
                                icon: const Icon(Icons.add_a_photo),
                              ),
                              if (_imagePath != null)
                                IconButton(
                                  tooltip: 'Supprimer',
                                  onPressed: () {
                                    setState(() {
                                      _imagePath = null;
                                    });
                                  },
                                  icon: const Icon(Icons.delete_outline),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedGender,
                          decoration: InputDecoration(
                            labelText: 'Sexe',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: _genderOptions
                              .map(
                                (g) => DropdownMenuItem(value: g, child: Text(g)),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedGender = value!;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<int>(
                          value: _selectedRingYear,
                          decoration: InputDecoration(
                            labelText: 'Année de bague',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: List.generate(
                            26,
                            (i) => DateTime.now().year - i,
                          )
                              .map(
                                (year) => DropdownMenuItem(
                                  value: year,
                                  child: Text(year.toString()),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _selectedRingYear = value;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          title: const Text('Date de naissance'),
                          subtitle: Text(
                            _selectedDate == null
                                ? 'Non renseignée'
                                : DateFormat('dd/MM/yyyy').format(_selectedDate!),
                          ),
                          trailing: Wrap(
                            spacing: 8,
                            children: [
                              if (_selectedDate != null)
                                IconButton(
                                  tooltip: 'Effacer',
                                  onPressed: () {
                                    setState(() {
                                      _selectedDate = null;
                                    });
                                  },
                                  icon: const Icon(Icons.clear),
                                ),
                              const Icon(Icons.calendar_today),
                            ],
                          ),
                          onTap: _selectDate,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedColor,
                          decoration: InputDecoration(
                            labelText: 'Couleur',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: _colorOptions
                              .map(
                                (c) => DropdownMenuItem(value: c, child: Text(c)),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _selectedColor = value;
                            });
                          },
                        ),
                        if (_selectedColor == 'Autre...') ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _colorCustomController,
                            decoration: InputDecoration(
                              labelText: 'Couleur (autre)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedBreed,
                          decoration: InputDecoration(
                            labelText: 'Race',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: _breedOptions
                              .map(
                                (b) => DropdownMenuItem(value: b, child: Text(b)),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _selectedBreed = value;
                            });
                          },
                        ),
                        if (_selectedBreed == 'Autre...') ...[
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _breedCustomController,
                            decoration: InputDecoration(
                              labelText: 'Race (autre)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedLifeStatus,
                          decoration: InputDecoration(
                            labelText: 'Statut',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: _lifeStatusOptions
                              .map(
                                (s) => DropdownMenuItem(value: s, child: Text(s)),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() {
                              _selectedLifeStatus = value;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _notesController,
                          decoration: InputDecoration(
                            labelText: 'Notes (optionnel)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          maxLines: 3,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Fermer'),
                  ),
                  if (widget.isEditing) ...[
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _updatePigeon,
                      child: const Text('Enregistrer'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().subtract(const Duration(days: 365)),
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final XFile? file = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null) return;
      setState(() {
        _imagePath = file.path;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur photo: $e')),
      );
    }
  }

  Future<void> _updatePigeon() async {
    try {
      final colorValue = _selectedColor == 'Autre...'
          ? _colorCustomController.text.trim()
          : _selectedColor;
      final breedValue = _selectedBreed == 'Autre...'
          ? _breedCustomController.text.trim()
          : _selectedBreed;

      final updatedPigeon = widget.pigeon.copyWith(
        name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
        gender: _selectedGender,
        ringYear: _selectedRingYear,
        birthDate: _selectedDate,
        color: colorValue,
        breed: breedValue,
        lifeStatus: _selectedLifeStatus,
        isActive: _selectedLifeStatus == 'Vivant',
        notes: _notesController.text.trim().isEmpty 
            ? null 
            : _notesController.text.trim(),
        imagePath: _imagePath,
        updatedAt: DateTime.now(),
      );

      await DatabaseService.updatePigeon(updatedPigeon);
      Navigator.pop(context);
      widget.onUpdated?.call();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${updatedPigeon.name ?? updatedPigeon.ringNumber} a été mis à jour')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }
}
