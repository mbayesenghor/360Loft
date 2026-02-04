import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/nest_cycle.dart';
import '../models/pairing.dart';
import '../models/pigeon.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';
import '../widgets/add_nest_cycle_dialog.dart';

class PairingDetailsScreen extends StatefulWidget {
  final String pairingId;

  const PairingDetailsScreen({super.key, required this.pairingId});

  @override
  State<PairingDetailsScreen> createState() => _PairingDetailsScreenState();
}

class _PairingDetailsScreenState extends State<PairingDetailsScreen> {
  bool _isLoading = true;
  Pairing? _pairing;
  Pigeon? _male;
  Pigeon? _female;
  List<NestCycle> _cycles = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final pairing = await DatabaseService.getPairingById(widget.pairingId);
      if (pairing == null) {
        setState(() {
          _pairing = null;
          _isLoading = false;
        });
        return;
      }
      final male = await DatabaseService.getPigeonById(pairing.maleId);
      final female = await DatabaseService.getPigeonById(pairing.femaleId);
      final cycles = await DatabaseService.getNestCyclesForPairing(pairing.id);

      setState(() {
        _pairing = pairing;
        _male = male;
        _female = female;
        _cycles = cycles;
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

  double? get _hatchRate {
    int eggs = 0;
    int hatched = 0;
    for (final c in _cycles) {
      eggs += c.eggsCount;
      hatched += c.hatchedCount;
    }
    if (eggs <= 0) return null;
    return hatched / eggs;
  }

  void _showAddCycle() {
    final pairing = _pairing;
    if (pairing == null) return;
    showDialog(
      context: context,
      builder: (context) => AddNestCycleDialog(
        pairingId: pairing.id,
        onSaved: _load,
      ),
    );
  }

  Future<void> _endPairing() async {
    final pairing = _pairing;
    if (pairing == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mettre fin au couple'),
        content: const Text('Confirmer la fin de mise en ménage ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirmer')),
        ],
      ),
    );

    if (confirmed != true) return;

    final updated = pairing.copyWith(
      unpairedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await DatabaseService.updatePairing(updated);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final pairing = _pairing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail couple'),
        actions: [
          IconButton(onPressed: _showAddCycle, icon: const Icon(Icons.add)),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : pairing == null
              ? Center(
                  child: Text(
                    'Couple introuvable',
                    style: GoogleFonts.poppins(color: AppColors.textMuted),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_male?.name ?? pairing.maleId} (${_male?.ringNumber ?? ''})  ×  ${_female?.name ?? pairing.femaleId} (${_female?.ringNumber ?? ''})',
                                style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Mise en ménage: ${pairing.pairedAt.day.toString().padLeft(2, '0')}/${pairing.pairedAt.month.toString().padLeft(2, '0')}/${pairing.pairedAt.year}',
                                style: GoogleFonts.poppins(color: AppColors.textMuted),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: (pairing.isActive ? AppColors.success : AppColors.textMuted)
                                          .withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      pairing.isActive ? 'Actif' : 'Terminé',
                                      style: GoogleFonts.poppins(
                                        color: pairing.isActive ? AppColors.success : AppColors.textMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    'Taux éclosion: ${_hatchRate == null ? '—' : '${(_hatchRate! * 100).round()}%'}',
                                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.navy),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (pairing.isActive)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: _endPairing,
                                    child: const Text('Mettre fin au couple'),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text(
                            'Nidées',
                            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          ElevatedButton(
                            onPressed: _showAddCycle,
                            child: const Text('Ajouter'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_cycles.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Icon(Icons.egg_alt, size: 48, color: AppColors.textMuted.withOpacity(0.6)),
                                const SizedBox(height: 8),
                                Text(
                                  'Aucune nidée enregistrée',
                                  style: GoogleFonts.poppins(color: AppColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ..._cycles.map((c) => _NestCycleCard(
                              cycle: c,
                              onDeleted: () async {
                                await DatabaseService.deleteNestCycle(c.id);
                                await _load();
                              },
                            )),
                    ],
                  ),
                ),
    );
  }
}

class _NestCycleCard extends StatelessWidget {
  final NestCycle cycle;
  final VoidCallback onDeleted;

  const _NestCycleCard({required this.cycle, required this.onDeleted});

  String _fmt(DateTime? d) {
    if (d == null) return '—';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final rate = cycle.hatchRate;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.teal.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.egg, color: AppColors.teal),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Ponte: ${_fmt(cycle.laidAt)}',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Supprimer la nidée'),
                        content: const Text('Confirmer la suppression ?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Annuler'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                            child: const Text('Supprimer'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) onDeleted();
                  },
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Éclosion prévue: ${_fmt(cycle.expectedHatchAt)}',
              style: GoogleFonts.poppins(color: AppColors.textMuted, fontSize: 12),
            ),
            Text(
              'Éclosion: ${_fmt(cycle.hatchedAt)} • Baguage: ${_fmt(cycle.ringedAt)}',
              style: GoogleFonts.poppins(color: AppColors.textMuted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'Œufs: ${cycle.eggsCount} • Éclos: ${cycle.hatchedCount}',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: AppColors.navy2),
                ),
                const Spacer(),
                Text(
                  rate == null ? '—' : '${(rate * 100).round()}%',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w700, color: AppColors.teal),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
