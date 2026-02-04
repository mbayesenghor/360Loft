import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/pigeon.dart';
import '../services/database_service.dart';
import '../widgets/pigeon_card.dart';
import 'pigeon_create_screen.dart';
import '../theme/app_colors.dart';

class PigeonsScreen extends StatefulWidget {
  const PigeonsScreen({super.key});

  @override
  State<PigeonsScreen> createState() => _PigeonsScreenState();
}

class _PigeonsScreenState extends State<PigeonsScreen> {
  List<Pigeon> _pigeons = [];
  List<Pigeon> _filteredPigeons = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _filterStatus = 'all';

  @override
  void initState() {
    super.initState();
    _loadPigeons();
  }

  Future<void> _loadPigeons() async {
    setState(() => _isLoading = true);
    try {
      final pigeons = await DatabaseService.getAllPigeons();
      setState(() {
        _pigeons = pigeons;
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _applyFilters() {
    _filteredPigeons = _pigeons.where((pigeon) {
      final name = pigeon.name ?? '';
      final matchesSearch = name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          pigeon.ringNumber.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesStatus = _filterStatus == 'all' ||
          (_filterStatus == 'active' && pigeon.isActive) ||
          (_filterStatus == 'inactive' && !pigeon.isActive);
      
      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _applyFilters();
    });
  }

  void _onFilterChanged(String status) {
    setState(() {
      _filterStatus = status;
      _applyFilters();
    });
  }

  void _showAddPigeonDialog() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PigeonCreateScreen(
          onCreated: _loadPigeons,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Pigeons'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddPigeonDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Rechercher un pigeon...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: _onSearchChanged,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilterChip(
                        label: const Text('Tous'),
                        selected: _filterStatus == 'all',
                        onSelected: (selected) => _onFilterChanged('all'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilterChip(
                        label: const Text('Actifs'),
                        selected: _filterStatus == 'active',
                        onSelected: (selected) => _onFilterChanged('active'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilterChip(
                        label: const Text('Inactifs'),
                        selected: _filterStatus == 'inactive',
                        onSelected: (selected) => _onFilterChanged('inactive'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredPigeons.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.pets,
                              size: 64,
                              color: AppColors.textMuted.withOpacity(0.6),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isNotEmpty || _filterStatus != 'all'
                                  ? 'Aucun pigeon trouvé'
                                  : 'Aucun pigeon enregistré',
                              style: GoogleFonts.poppins(
                                color: AppColors.textMuted,
                                fontSize: 16,
                              ),
                            ),
                            if (_searchQuery.isEmpty && _filterStatus == 'all')
                              ElevatedButton(
                                onPressed: _showAddPigeonDialog,
                                child: const Text('Ajouter un pigeon'),
                              ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredPigeons.length,
                        itemBuilder: (context, index) {
                          final pigeon = _filteredPigeons[index];
                          return PigeonCard(
                            pigeon: pigeon,
                            onUpdated: _loadPigeons,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
