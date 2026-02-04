import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/race.dart';
import '../services/database_service.dart';
import '../widgets/race_card.dart';
import '../widgets/add_race_dialog.dart';
import '../theme/app_colors.dart';

class RacesScreen extends StatefulWidget {
  const RacesScreen({super.key});

  @override
  State<RacesScreen> createState() => _RacesScreenState();
}

class _RacesScreenState extends State<RacesScreen> {
  List<Race> _races = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRaces();
  }

  Future<void> _loadRaces() async {
    setState(() => _isLoading = true);
    try {
      final races = await DatabaseService.getAllRaces();
      setState(() {
        _races = races;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _showAddRaceDialog() {
    showDialog(
      context: context,
      builder: (context) => AddRaceDialog(
        onRaceAdded: () => _loadRaces(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Courses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddRaceDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _races.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.directions_run,
                        size: 64,
                        color: AppColors.textMuted.withOpacity(0.6),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Aucune course enregistrée',
                        style: GoogleFonts.poppins(
                          color: AppColors.textMuted,
                          fontSize: 16,
                        ),
                      ),
                      ElevatedButton(
                        onPressed: _showAddRaceDialog,
                        child: const Text('Ajouter une course'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _races.length,
                  itemBuilder: (context, index) {
                    final race = _races[index];
                    return RaceCard(
                      race: race,
                      onUpdated: _loadRaces,
                    );
                  },
                ),
    );
  }
}
