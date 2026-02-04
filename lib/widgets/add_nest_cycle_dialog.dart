import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';

import '../models/nest_cycle.dart';
import '../services/database_service.dart';

class AddNestCycleDialog extends StatefulWidget {
  final String pairingId;
  final VoidCallback onSaved;

  const AddNestCycleDialog({
    super.key,
    required this.pairingId,
    required this.onSaved,
  });

  @override
  State<AddNestCycleDialog> createState() => _AddNestCycleDialogState();
}

class _AddNestCycleDialogState extends State<AddNestCycleDialog> {
  final _formKey = GlobalKey<FormState>();
  final _eggsController = TextEditingController(text: '2');
  final _hatchedController = TextEditingController(text: '0');
  final _notesController = TextEditingController();

  DateTime _laidAt = DateTime.now();
  DateTime? _expectedHatchAt;
  DateTime? _hatchedAt;
  DateTime? _ringedAt;

  @override
  void initState() {
    super.initState();
    _expectedHatchAt = _laidAt.add(const Duration(days: 18));
  }

  @override
  void dispose() {
    _eggsController.dispose();
    _hatchedController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required DateTime initial, required void Function(DateTime) onPicked}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2010),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final eggs = int.parse(_eggsController.text.trim());
    final hatched = int.parse(_hatchedController.text.trim());

    final cycle = NestCycle(
      id: const Uuid().v4(),
      pairingId: widget.pairingId,
      laidAt: _laidAt,
      expectedHatchAt: _expectedHatchAt,
      hatchedAt: _hatchedAt,
      ringedAt: _ringedAt,
      eggsCount: eggs,
      hatchedCount: hatched,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await DatabaseService.insertNestCycle(cycle);
    if (!mounted) return;
    Navigator.pop(context);
    widget.onSaved();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nidée ajoutée')),
    );
  }

  String _fmt(DateTime? d) {
    if (d == null) return '—';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxHeight: 720, maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ajouter une nidée',
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Date de ponte'),
                  subtitle: Text(_fmt(_laidAt)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _pickDate(
                    initial: _laidAt,
                    onPicked: (d) {
                      setState(() {
                        _laidAt = d;
                        _expectedHatchAt = d.add(const Duration(days: 18));
                      });
                    },
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Éclosion prévue'),
                  subtitle: Text(_fmt(_expectedHatchAt)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _pickDate(
                    initial: _expectedHatchAt ?? _laidAt.add(const Duration(days: 18)),
                    onPicked: (d) => setState(() => _expectedHatchAt = d),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Éclosion (réelle)'),
                  subtitle: Text(_fmt(_hatchedAt)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _pickDate(
                    initial: _hatchedAt ?? (_expectedHatchAt ?? _laidAt.add(const Duration(days: 18))),
                    onPicked: (d) => setState(() => _hatchedAt = d),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Baguage'),
                  subtitle: Text(_fmt(_ringedAt)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _pickDate(
                    initial: _ringedAt ?? (_hatchedAt ?? _laidAt),
                    onPicked: (d) => setState(() => _ringedAt = d),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _eggsController,
                        decoration: InputDecoration(
                          labelText: 'Nombre d\'œufs',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          if (n == null) return 'Nombre invalide';
                          if (n <= 0) return 'Doit être > 0';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _hatchedController,
                        decoration: InputDecoration(
                          labelText: 'Éclos',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          if (n == null) return 'Nombre invalide';
                          if (n < 0) return 'Doit être >= 0';
                          final eggs = int.tryParse(_eggsController.text.trim()) ?? 0;
                          if (eggs > 0 && n > eggs) return 'Éclos > œufs';
                          return null;
                        },
                      ),
                    ),
                  ],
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
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
                    const SizedBox(width: 12),
                    ElevatedButton(onPressed: _save, child: const Text('Ajouter')),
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
