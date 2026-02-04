import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../models/pairing.dart';
import '../models/pigeon.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';

class PairingCreateScreen extends StatefulWidget {
  const PairingCreateScreen({
    super.key,
    this.onCreated,
  });

  final VoidCallback? onCreated;

  @override
  State<PairingCreateScreen> createState() => _PairingCreateScreenState();
}

class _PairingCreateScreenState extends State<PairingCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  List<Pigeon> _males = [];
  List<Pigeon> _females = [];

  String? _maleId;
  String? _femaleId;
  DateTime _pairedAt = DateTime.now();

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPigeons();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadPigeons() async {
    setState(() => _isLoading = true);
    try {
      final pigeons = await DatabaseService.getAllPigeons();
      final active = pigeons.where((p) => p.isActive).toList();
      if (!mounted) return;
      setState(() {
        _males = active.where((p) => p.gender == 'Mâle').toList();
        _females = active.where((p) => p.gender == 'Femelle').toList();
        _maleId = _males.isNotEmpty ? _males.first.id : null;
        _femaleId = _females.isNotEmpty ? _females.first.id : null;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  Future<void> _selectPairedAt() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _pairedAt,
      firstDate: DateTime(2010),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _pairedAt = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _pairedAt.hour,
          _pairedAt.minute,
        );
      });
    }
  }

  String _label(Pigeon p) => '${p.name} (${p.ringNumber})';

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;
    if (_maleId == null || _femaleId == null) return;

    if (_maleId == _femaleId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le mâle et la femelle doivent être différents'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final pairing = Pairing(
        id: const Uuid().v4(),
        maleId: _maleId!,
        femaleId: _femaleId!,
        pairedAt: _pairedAt,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await DatabaseService.insertPairing(pairing);

      widget.onCreated?.call();

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Couple créé')),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter un couple'),
        actions: [
          IconButton(
            tooltip: 'Enregistrer',
            onPressed: _isSaving ? null : _save,
            icon: const Icon(Icons.check),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        value: _maleId,
                        decoration: const InputDecoration(labelText: 'Mâle'),
                        items: _males
                            .map(
                              (p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(_label(p)),
                              ),
                            )
                            .toList(),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Sélectionne un mâle'
                            : null,
                        onChanged: (v) => setState(() => _maleId = v),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _femaleId,
                        decoration: const InputDecoration(labelText: 'Femelle'),
                        items: _females
                            .map(
                              (p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(_label(p)),
                              ),
                            )
                            .toList(),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Sélectionne une femelle'
                            : null,
                        onChanged: (v) => setState(() => _femaleId = v),
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Date de mise en ménage'),
                        subtitle: Text(
                          '${_pairedAt.day.toString().padLeft(2, '0')}/${_pairedAt.month.toString().padLeft(2, '0')}/${_pairedAt.year}',
                        ),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: _selectPairedAt,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        decoration:
                            const InputDecoration(labelText: 'Notes (optionnel)'),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      if (_isSaving) const LinearProgressIndicator(),
                      const SizedBox(height: 16),
                      if (_males.isEmpty || _females.isEmpty)
                        Text(
                          'Ajoute au moins un mâle et une femelle actifs pour créer un couple.',
                          style: GoogleFonts.poppins(color: AppColors.textMuted),
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
