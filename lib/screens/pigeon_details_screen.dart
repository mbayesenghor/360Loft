import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../models/pigeon.dart';
import '../screens/image_viewer_screen.dart';
import '../screens/pedigree_screen.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';
import '../utils/image_provider_helper.dart';

class PigeonDetailsScreen extends StatefulWidget {
  const PigeonDetailsScreen({
    super.key,
    required this.pigeon,
    this.startEditing = false,
    this.onUpdated,
  });

  final Pigeon pigeon;
  final bool startEditing;
  final VoidCallback? onUpdated;

  @override
  State<PigeonDetailsScreen> createState() => _PigeonDetailsScreenState();
}

class _PigeonDetailsScreenState extends State<PigeonDetailsScreen> {
  late bool _isEditing;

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
  List<Pigeon> _allPigeons = [];
  bool _isLoadingParents = true;
  String? _selectedFatherId;
  String? _selectedMotherId;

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
    _isEditing = widget.startEditing;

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

    _selectedFatherId = widget.pigeon.fatherId;
    _selectedMotherId = widget.pigeon.motherId;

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
  void dispose() {
    _nameController.dispose();
    _colorCustomController.dispose();
    _breedCustomController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.pigeon.name ?? widget.pigeon.ringNumber;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier' : displayName),
        actions: [
          if (!_isEditing)
            IconButton(
              tooltip: 'Modifier',
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            ),
          if (_isEditing)
            IconButton(
              tooltip: 'Enregistrer',
              icon: const Icon(Icons.check),
              onPressed: _save,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _isEditing ? _buildEdit() : _buildReadOnly(),
        ),
      ),
    );
  }

  Widget _buildReadOnly() {
    final byId = <String, Pigeon>{
      for (final p in _allPigeons) p.id: p,
    };
    final father = widget.pigeon.fatherId == null
        ? null
        : byId[widget.pigeon.fatherId!];
    final mother = widget.pigeon.motherId == null
        ? null
        : byId[widget.pigeon.motherId!];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PedigreeScreen(pigeonId: widget.pigeon.id),
                ),
              );
            },
            icon: const Icon(Icons.account_tree_outlined),
            label: const Text('Pedigree'),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: _PigeonPhotoHero(
            imagePath: widget.pigeon.imagePath,
            heroTag: 'pigeon-photo-${widget.pigeon.id}',
            onTap: widget.pigeon.imagePath == null
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ImageViewerScreen(
                          imagePath: widget.pigeon.imagePath!,
                          heroTag: 'pigeon-photo-${widget.pigeon.id}',
                        ),
                      ),
                    );
                  },
          ),
        ),
        const SizedBox(height: 16),
        _buildDetailRow('Numéro de bague', widget.pigeon.ringNumber),
        _buildDetailRow('Année de bague', widget.pigeon.ringYear.toString()),
        _buildDetailRow('Nom', widget.pigeon.name ?? '—'),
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
        _buildDetailRow(
          'Père',
          widget.pigeon.fatherId == null
              ? '—'
              : (father == null
                  ? widget.pigeon.fatherId!
                  : '${father.name ?? father.ringNumber} (${father.ringNumber})'),
        ),
        _buildDetailRow(
          'Mère',
          widget.pigeon.motherId == null
              ? '—'
              : (mother == null
                  ? widget.pigeon.motherId!
                  : '${mother.name ?? mother.ringNumber} (${mother.ringNumber})'),
        ),
        _buildDetailRow('Statut', widget.pigeon.lifeStatus),
        if (widget.pigeon.notes != null && widget.pigeon.notes!.isNotEmpty)
          _buildDetailRow('Notes', widget.pigeon.notes!),
      ],
    );
  }

  Widget _buildEdit() {
    final fathers = _allPigeons
        .where((p) => p.id != widget.pigeon.id)
        .where((p) => p.gender != 'Femelle')
        .toList(growable: false);
    final mothers = _allPigeons
        .where((p) => p.id != widget.pigeon.id)
        .where((p) => p.gender != 'Mâle')
        .toList(growable: false);

    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: Colors.transparent,
            backgroundImage: imageProviderFromPath(_imagePath),
            child: _imagePath == null ? const Icon(Icons.photo_camera) : null,
          ),
          title: const Text('Photo'),
          subtitle: Text(_imagePath == null ? 'Aucune photo' : 'Photo sélectionnée'),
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
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'Nom'),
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
          ),
        ],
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
            onPressed: _save,
            child: const Text('Enregistrer'),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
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
                color: AppColors.text,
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
    if (picked == null) return;
    setState(() {
      _selectedDate = picked;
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
    try {
      final colorValue = _selectedColor == 'Autre...'
          ? _colorCustomController.text.trim()
          : _selectedColor;
      final breedValue = _selectedBreed == 'Autre...'
          ? _breedCustomController.text.trim()
          : _selectedBreed;

      final updated = widget.pigeon.copyWith(
        name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
        gender: _selectedGender,
        ringYear: _selectedRingYear,
        birthDate: _selectedDate,
        color: colorValue,
        breed: breedValue,
        fatherId: _selectedFatherId,
        motherId: _selectedMotherId,
        lifeStatus: _selectedLifeStatus,
        isActive: _selectedLifeStatus == 'Vivant',
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        imagePath: _imagePath,
        updatedAt: DateTime.now(),
      );

      await DatabaseService.updatePigeon(updated);
      widget.onUpdated?.call();

      if (!mounted) return;
      setState(() {
        _isEditing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${updated.name ?? updated.ringNumber} a été mis à jour')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }
}

class _PigeonPhotoHero extends StatelessWidget {
  const _PigeonPhotoHero({
    required this.imagePath,
    required this.heroTag,
    required this.onTap,
  });

  final String? imagePath;
  final String heroTag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final provider = imageProviderFromPath(imagePath);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(72),
        child: Hero(
          tag: heroTag,
          child: CircleAvatar(
            radius: 56,
            backgroundColor: AppColors.navy.withOpacity(0.08),
            backgroundImage: provider,
            child: provider == null
                ? const Icon(Icons.photo_camera)
                : null,
          ),
        ),
      ),
    );
  }
}
