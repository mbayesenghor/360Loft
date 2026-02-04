import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../models/pigeon.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';
import '../utils/image_provider_helper.dart';

class PigeonCreateScreen extends StatefulWidget {
  const PigeonCreateScreen({
    super.key,
    this.onCreated,
  });

  final VoidCallback? onCreated;

  @override
  State<PigeonCreateScreen> createState() => _PigeonCreateScreenState();
}

class _PigeonCreateScreenState extends State<PigeonCreateScreen> {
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
  DateTime? _selectedBirthDate;

  List<Pigeon> _allPigeons = [];
  bool _isLoadingParents = true;
  String? _selectedFatherId;
  String? _selectedMotherId;

  bool _isSaving = false;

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
  void initState() {
    super.initState();
    _loadParents();
  }

  Future<void> _loadParents() async {
    try {
      final all = await DatabaseService.getAllPigeons();
      if (!mounted) return;
      setState(() {
        _allPigeons = all;
        _isLoadingParents = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingParents = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fathers = _allPigeons
        .where((p) => p.gender != 'Femelle')
        .toList(growable: false);
    final mothers = _allPigeons
        .where((p) => p.gender != 'Mâle')
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter un pigeon'),
        actions: [
          IconButton(
            tooltip: 'Enregistrer',
            onPressed: _isSaving ? null : _save,
            icon: const Icon(Icons.check),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextFormField(
                  controller: _ringNumberController,
                  decoration: const InputDecoration(labelText: 'Numéro de bague'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Veuillez entrer un numéro de bague';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: _selectedRingYear,
                  decoration: const InputDecoration(labelText: 'Année de bague'),
                  items: List.generate(26, (i) => DateTime.now().year - i)
                      .map((year) => DropdownMenuItem(
                            value: year,
                            child: Text(year.toString()),
                          ))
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
                  decoration: const InputDecoration(labelText: 'Nom (optionnel)'),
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
                  subtitle:
                      Text(_imagePath == null ? 'Aucune photo' : 'Photo sélectionnée'),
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
                  decoration: const InputDecoration(labelText: 'Sexe'),
                  items: _genderOptions
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _selectedGender = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Date de naissance'),
                  subtitle: Text(
                    _selectedBirthDate == null
                        ? 'Non renseignée'
                        : '${_selectedBirthDate!.day}/${_selectedBirthDate!.month}/${_selectedBirthDate!.year}',
                  ),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      if (_selectedBirthDate != null)
                        IconButton(
                          tooltip: 'Effacer',
                          onPressed: () {
                            setState(() {
                              _selectedBirthDate = null;
                            });
                          },
                          icon: const Icon(Icons.clear),
                        ),
                      const Icon(Icons.calendar_today),
                    ],
                  ),
                  onTap: _selectBirthDate,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  value: _selectedFatherId,
                  decoration: const InputDecoration(labelText: 'Père (optionnel)'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Aucun'),
                    ),
                    ...fathers.map(
                      (p) => DropdownMenuItem<String?>(
                        value: p.id,
                        child: Text('${p.name ?? p.ringNumber} (${p.ringNumber})'),
                      ),
                    ),
                  ],
                  onChanged: _isLoadingParents
                      ? null
                      : (value) {
                          setState(() {
                            _selectedFatherId = value;
                          });
                        },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  value: _selectedMotherId,
                  decoration: const InputDecoration(labelText: 'Mère (optionnel)'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Aucune'),
                    ),
                    ...mothers.map(
                      (p) => DropdownMenuItem<String?>(
                        value: p.id,
                        child: Text('${p.name ?? p.ringNumber} (${p.ringNumber})'),
                      ),
                    ),
                  ],
                  onChanged: _isLoadingParents
                      ? null
                      : (value) {
                          setState(() {
                            _selectedMotherId = value;
                          });
                        },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedColor,
                  decoration: const InputDecoration(labelText: 'Couleur'),
                  items: _colorOptions
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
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
                    decoration: const InputDecoration(labelText: 'Couleur (autre)'),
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
                  decoration: const InputDecoration(labelText: 'Race'),
                  items: _breedOptions
                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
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
                    decoration: const InputDecoration(labelText: 'Race (autre)'),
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
                  decoration: const InputDecoration(labelText: 'Statut'),
                  items: _lifeStatusOptions
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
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
                  decoration: const InputDecoration(labelText: 'Notes (optionnel)'),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    child: const Text('Enregistrer'),
                  ),
                ),
                if (_isSaving) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
                const SizedBox(height: 16),
                Text(
                  'Le numéro de bague est obligatoire. Le nom et la date de naissance sont optionnels.',
                  style: TextStyle(color: AppColors.textMuted),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectBirthDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthDate ?? DateTime.now().subtract(const Duration(days: 365)),
      firstDate: DateTime(2010),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      _selectedBirthDate = picked;
    });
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
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur photo: $e')),
      );
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final ringNumber = _ringNumberController.text.trim();
      final existing = await DatabaseService.getPigeonByRingNumber(ringNumber);
      if (existing != null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ce numéro de bague existe déjà')),
        );
        setState(() {
          _isSaving = false;
        });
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
        ringNumber: ringNumber,
        ringYear: _selectedRingYear,
        name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
        gender: _selectedGender,
        birthDate: _selectedBirthDate,
        color: colorValue,
        breed: breedValue,
        fatherId: _selectedFatherId,
        motherId: _selectedMotherId,
        isActive: _selectedLifeStatus == 'Vivant',
        lifeStatus: _selectedLifeStatus,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        imagePath: _imagePath,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await DatabaseService.insertPigeon(pigeon);

      widget.onCreated?.call();

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${pigeon.name ?? pigeon.ringNumber} a été ajouté')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
}
