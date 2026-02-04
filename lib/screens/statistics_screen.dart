import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/pigeon.dart';
import '../models/pairing.dart';
import '../models/race.dart';
import '../services/database_service.dart';
import '../theme/app_colors.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  List<Pigeon> _pigeons = [];
  List<Race> _races = [];
  List<Pairing> _pairings = [];
  bool _isLoading = true;

  Map<String, int> _getCouplesStats() {
    final total = _pairings.length;
    final active = _pairings.where((p) => p.isActive).length;
    final ended = total - active;
    return {
      'Total': total,
      'Actifs': active,
      'Terminés': ended,
    };
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final pigeons = await DatabaseService.getAllPigeons();
      final races = await DatabaseService.getAllRaces();
      final pairings = await DatabaseService.getAllPairings();
      setState(() {
        _pigeons = pigeons;
        _races = races;
        _pairings = pairings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Map<String, int> _getGenderStats() {
    final males = _pigeons.where((p) => p.gender == 'Mâle').length;
    final females = _pigeons.where((p) => p.gender == 'Femelle').length;
    final unknown = _pigeons.length - males - females;
    return {'Mâle': males, 'Femelle': females, 'Inconnu': unknown};
  }

  Map<String, int> _getAgeStats() {
    final ageGroups = <String, int>{};
    for (final pigeon in _pigeons) {
      final age = pigeon.age;
      String group;
      if (age == null) {
        group = 'Inconnu';
      } else if (age < 1) {
        group = 'Pigeonneaux';
      } else if (age < 2) {
        group = 'Jeunes';
      } else if (age < 4) {
        group = 'Adultes';
      } else {
        group = 'Vieux';
      }
      ageGroups[group] = (ageGroups[group] ?? 0) + 1;
    }
    return ageGroups;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final genderStats = _getGenderStats();
    final ageStats = _getAgeStats();
    final couplesStats = _getCouplesStats();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vue d\'ensemble',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth = (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: itemWidth,
                      child: _buildOverviewCard(
                        'Total Pigeons',
                        _pigeons.length.toString(),
                        Icons.pets,
                        AppColors.navy,
                      ),
                    ),
                    SizedBox(
                      width: itemWidth,
                      child: _buildOverviewCard(
                        'Total Couples',
                        _pairings.length.toString(),
                        Icons.favorite,
                        AppColors.teal2,
                      ),
                    ),
                    SizedBox(
                      width: itemWidth,
                      child: _buildOverviewCard(
                        'Total Courses',
                        _races.length.toString(),
                        Icons.directions_run,
                        AppColors.teal,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Couples',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 16),
            _buildCouplesStatsCard(couplesStats),
            const SizedBox(height: 24),
            Text(
              'Répartition par sexe',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 16),
            _buildGenderChart(genderStats),
            const SizedBox(height: 24),
            Text(
              'Répartition par âge',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 16),
            _buildAgeChart(ageStats),
            const SizedBox(height: 24),
            Text(
              'Performance des courses',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 16),
            _buildPerformanceSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouplesStatsCard(Map<String, int> stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildCouplesChip('Total', stats['Total'] ?? 0, AppColors.teal2),
            _buildCouplesChip('Actifs', stats['Actifs'] ?? 0, AppColors.success),
            _buildCouplesChip('Terminés', stats['Terminés'] ?? 0, AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildCouplesChip(String label, int value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Text(
            '$value',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildGenderChart(Map<String, int> stats) {
    final total = stats.values.fold(0, (a, b) => a + b);
    if (total == 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              'Aucune donnée disponible',
              style: GoogleFonts.poppins(color: AppColors.textMuted),
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: stats.entries.map((entry) {
                final percentage = total > 0 ? (entry.value / total * 100).round() : 0;

                final color = entry.key == 'Mâle'
                    ? AppColors.navy
                    : entry.key == 'Femelle'
                        ? AppColors.teal
                        : AppColors.textMuted;

                return Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Center(
                        child: Text(
                          '$percentage%',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entry.key,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${entry.value}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgeChart(Map<String, int> stats) {
    if (stats.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              'Aucune donnée disponible',
              style: GoogleFonts.poppins(color: AppColors.textMuted),
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: stats.entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: Text(
                      entry.key,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: entry.value / _pigeons.length,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.teal,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${entry.value}',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildPerformanceSection() {
    if (_races.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Text(
              'Aucune course enregistrée',
              style: GoogleFonts.poppins(color: AppColors.textMuted),
            ),
          ),
        ),
      );
    }

    final totalDistance = _races.fold<double>(0, (sum, race) => sum + race.distance);
    final avgDistance = totalDistance / _races.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildPerformanceItem(
                    'Distance moyenne',
                    '${avgDistance.toStringAsFixed(1)} km',
                    Icons.straighten,
                  ),
                ),
                Expanded(
                  child: _buildPerformanceItem(
                    'Distance totale',
                    '${totalDistance.toStringAsFixed(1)} km',
                    Icons.add_road,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.navy2, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.navy2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: AppColors.textMuted,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
