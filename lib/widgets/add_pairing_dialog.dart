import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../models/pairing.dart';
import '../models/pigeon.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';

class AddPairingDialog extends StatefulWidget {
  final VoidCallback onSaved;

  const AddPairingDialog({
    super.key,
    required this.onSaved,
  });

  @override
  State<AddPairingDialog> createState() => _AddPairingDialogState();
}

class _AddPairingDialogState extends State<AddPairingDialog> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  List<Pigeon> _males = [];
  List<Pigeon> _females = [];

  String? _maleId;
  String? _femaleId;
  DateTime _pairedAt = DateTime.now();

  bool _isLoading = true;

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
      setState(() {
        _males = active.where((p) => p.gender == 'Mâle').toList();
        _females = active.where((p) => p.gender == 'Femelle').toList();
        _maleId = _males.isNotEmpty ? _males.first.id : null;
        _femaleId = _females.isNotEmpty ? _females.first.id : null;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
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
    if (!_formKey.currentState!.validate()) return;
    if (_maleId == null || _femaleId == null) return;

    if (_maleId == _femaleId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le mâle et la femelle doivent être différents'), backgroundColor: AppColors.danger),
      );
      return;
    }

    final pairing = Pairing(
      id: const Uuid().v4(),
      maleId: _maleId!,
      femaleId: _femaleId!,
      pairedAt: _pairedAt,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await DatabaseService.insertPairing(pairing);
    if (!mounted) return;
    Navigator.pop(context);
    widget.onSaved();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Couple créé')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxHeight: 640, maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: _isLoading
              ? const SizedBox(height: 180, child: Center(child: CircularProgressIndicator()))
              : Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Créer un couple',
                        style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _maleId,
                        decoration: InputDecoration(
                          labelText: 'Mâle',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: _males
                            .map((p) => DropdownMenuItem(value: p.id, child: Text(_label(p))))
                            .toList(),
                        validator: (v) => (v == null || v.isEmpty) ? 'Sélectionne un mâle' : null,
                        onChanged: (v) => setState(() => _maleId = v),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _femaleId,
                        decoration: InputDecoration(
                          labelText: 'Femelle',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: _females
                            .map((p) => DropdownMenuItem(value: p.id, child: Text(_label(p))))
                            .toList(),
                        validator: (v) => (v == null || v.isEmpty) ? 'Sélectionne une femelle' : null,
                        onChanged: (v) => setState(() => _femaleId = v),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Date de mise en ménage'),
                        subtitle: Text('${_pairedAt.day.toString().padLeft(2, '0')}/${_pairedAt.month.toString().padLeft(2, '0')}/${_pairedAt.year}'),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: _selectPairedAt,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _notesController,
                        decoration: InputDecoration(
                          labelText: 'Notes (optionnel)',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Annuler'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: _save,
                            child: const Text('Créer'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
