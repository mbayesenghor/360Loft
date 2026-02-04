import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/pigeon.dart';
import '../services/database_service.dart';
import '../utils/image_provider_helper.dart';

class AddPigeonDialog extends StatefulWidget {
  final VoidCallback onPigeonAdded;

  const AddPigeonDialog({
    super.key,
    required this.onPigeonAdded,
  });

  @override
  State<AddPigeonDialog> createState() => _AddPigeonDialogState();
}

class _AddPigeonDialogState extends State<AddPigeonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _ringNumberController = TextEditingController();
  final _nameController = TextEditingController();
  final _colorCustomController = TextEditingController();
  final _breedCustomController = TextEditingController();
  final _notesController = TextEditingController();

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

  String _selectedGender = _genderOptions.first;
  String _selectedLifeStatus = _lifeStatusOptions.first;
  int _selectedRingYear = DateTime.now().year;
  String _selectedColor = _colorOptions.first;
  String _selectedBreed = _breedOptions.first;
  DateTime? _selectedDate;

  @override
  void dispose() {
    _ringNumberController.dispose();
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
              Text(
                'Ajouter un pigeon',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _ringNumberController,
                          decoration: InputDecoration(
                            labelText: 'Numéro de bague',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer un numéro de bague';
                            }
                            return null;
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
                            _imagePath == null
                                ? 'Aucune photo'
                                : 'Photo sélectionnée',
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
                                (g) => DropdownMenuItem(
                                  value: g,
                                  child: Text(g),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedGender = value!;
                            });
                          },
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
                                (c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c),
                                ),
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
                            validator: (value) {
                              if (_selectedColor != 'Autre...') return null;
                              if (value == null || value.trim().isEmpty) {
                                return 'Veuillez entrer une couleur';
                              }
                              return null;
                            },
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
                                (b) => DropdownMenuItem(
                                  value: b,
                                  child: Text(b),
                                ),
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
                            validator: (value) {
                              if (_selectedBreed != 'Autre...') return null;
                              if (value == null || value.trim().isEmpty) {
                                return 'Veuillez entrer une race';
                              }
                              return null;
                            },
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
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s),
                                ),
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
                        ListTile(
                          title: const Text('Date de naissance'),
                          subtitle: Text(
                            _selectedDate == null
                                ? 'Non renseignée'
                                : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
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
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _addPigeon,
                    child: const Text('Ajouter'),
                  ),
                ],
              ),
            ],
          ),
        ),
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

  Future<void> _addPigeon() async {
    if (_formKey.currentState!.validate()) {
      try {
        final existingPigeon = await DatabaseService.getPigeonByRingNumber(
          _ringNumberController.text.trim(),
        );
        
        if (existingPigeon != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ce numéro de bague existe déjà'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        final colorValue = _selectedColor == 'Autre...'
            ? _colorCustomController.text.trim()
            : _selectedColor;
        final breedValue = _selectedBreed == 'Autre...'
            ? _breedCustomController.text.trim()
            : _selectedBreed;

        final pigeon = Pigeon(
          id: const Uuid().v4(),
          ringNumber: _ringNumberController.text.trim(),
          ringYear: _selectedRingYear,
          name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
          gender: _selectedGender,
          birthDate: _selectedDate,
          color: colorValue,
          breed: breedValue,
          isActive: _selectedLifeStatus == 'Vivant',
          lifeStatus: _selectedLifeStatus,
          notes: _notesController.text.trim().isEmpty 
              ? null 
              : _notesController.text.trim(),
          imagePath: _imagePath,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await DatabaseService.insertPigeon(pigeon);
        Navigator.pop(context);
        widget.onPigeonAdded();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${pigeon.name ?? pigeon.ringNumber} a été ajouté')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }
}
