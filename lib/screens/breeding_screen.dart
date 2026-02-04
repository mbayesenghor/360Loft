import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/nest_cycle.dart';
import '../models/pairing.dart';
import '../models/pigeon.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';
import 'pairing_create_screen.dart';
import 'pairing_details_screen.dart';

class BreedingScreen extends StatefulWidget {
  const BreedingScreen({super.key});

  @override
  State<BreedingScreen> createState() => _BreedingScreenState();
}

class _BreedingScreenState extends State<BreedingScreen> {
  bool _isLoading = true;
  List<Pairing> _pairings = [];
  Map<String, Pigeon> _pigeonsById = {};
  final bool _activeOnly = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    try {
      final pigeons = await DatabaseService.getAllPigeons();
      final pairings = await DatabaseService.getAllPairings(activeOnly: _activeOnly);
      setState(() {
        _pigeonsById = {for (final p in pigeons) p.id: p};
        _pairings = pairings;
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

  Future<void> _showAddPairing() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PairingCreateScreen(
          onCreated: _load,
        ),
      ),
    );
  }

  String _pigeonLabel(String? id) {
    if (id == null) return '—';
    final p = _pigeonsById[id];
    if (p == null) return id;
    return '${p.name} (${p.ringNumber})';
  }

  Future<double?> _pairingHatchRate(String pairingId) async {
    final cycles = await DatabaseService.getNestCyclesForPairing(pairingId);
    int eggs = 0;
    int hatched = 0;
    for (final c in cycles) {
      eggs += c.eggsCount;
      hatched += c.hatchedCount;
    }
    if (eggs <= 0) return null;
    return hatched / eggs;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Élevage'),
        actions: [
          IconButton(
            onPressed: _showAddPairing,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pairings.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.egg_alt, size: 64, color: AppColors.textMuted.withOpacity(0.6)),
                      const SizedBox(height: 12),
                      Text(
                        'Aucun couple enregistré',
                        style: GoogleFonts.poppins(color: AppColors.textMuted, fontSize: 16),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _showAddPairing,
                        child: const Text('Créer un couple'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _pairings.length,
                    itemBuilder: (context, index) {
                      final pairing = _pairings[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.teal.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.favorite, color: AppColors.teal),
                          ),
                          title: Text(
                            '${_pigeonLabel(pairing.maleId)}  ×  ${_pigeonLabel(pairing.femaleId)}',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                          subtitle: FutureBuilder<double?>(
                            future: _pairingHatchRate(pairing.id),
                            builder: (context, snapshot) {
                              final rate = snapshot.data;
                              final rateText = rate == null ? '—' : '${(rate * 100).round()}%';
                              return Text(
                                'Mise en ménage: ${pairing.pairedAt.day.toString().padLeft(2, '0')}/${pairing.pairedAt.month.toString().padLeft(2, '0')}/${pairing.pairedAt.year} • Taux éclosion: $rateText',
                                style: GoogleFonts.poppins(color: AppColors.textMuted, fontSize: 12),
                              );
                            },
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PairingDetailsScreen(pairingId: pairing.id),
                              ),
                            );
                            _load();
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
