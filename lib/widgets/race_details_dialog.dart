import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/race.dart';
import '../services/database_service.dart';
import '../widgets/add_race_result_dialog.dart';
import '../theme/app_colors.dart';

class RaceDetailsDialog extends StatefulWidget {
  final Race race;
  final bool isEditing;
  final VoidCallback? onUpdated;

  const RaceDetailsDialog({
    super.key,
    required this.race,
    this.isEditing = false,
    this.onUpdated,
  });

  @override
  State<RaceDetailsDialog> createState() => _RaceDetailsDialogState();
}

class _RaceDetailsDialogState extends State<RaceDetailsDialog> {
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _distanceController;
  late TextEditingController _weatherController;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  List<RaceResult> _results = [];
  bool _isLoadingResults = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.race.name);
    _locationController = TextEditingController(text: widget.race.departureLocation);
    _distanceController = TextEditingController(text: widget.race.distance.toString());
    _weatherController = TextEditingController(text: widget.race.weatherConditions);
    _selectedDate = widget.race.date;
    _selectedTime = TimeOfDay.fromDateTime(widget.race.date);
    _loadResults();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _distanceController.dispose();
    _weatherController.dispose();
    super.dispose();
  }

  Future<void> _loadResults() async {
    try {
      final results = await DatabaseService.getRaceResults(widget.race.id);
      setState(() {
        _results = results;
        _isLoadingResults = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingResults = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxHeight: 700),
        width: 600,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    widget.isEditing ? 'Modifier la course' : 'Détails de la course',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (!widget.isEditing)
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () {
                        Navigator.pop(context);
                        showDialog(
                          context: context,
                          builder: (context) => RaceDetailsDialog(
                            race: widget.race,
                            isEditing: true,
                            onUpdated: widget.onUpdated,
                          ),
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!widget.isEditing) ...[
                        _buildDetailRow('Nom', widget.race.name),
                        _buildDetailRow('Lieu de départ', widget.race.departureLocation),
                        _buildDetailRow('Distance', '${widget.race.distance.toStringAsFixed(1)} km'),
                        _buildDetailRow('Date', DateFormat('dd/MM/yyyy').format(widget.race.date)),
                        _buildDetailRow('Heure', DateFormat('HH:mm').format(widget.race.date)),
                        _buildDetailRow('Conditions météo', widget.race.weatherConditions),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Text(
                              'Résultats',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: _showAddResultDialog,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _isLoadingResults
                            ? const Center(child: CircularProgressIndicator())
                            : _results.isEmpty
                                ? Center(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.list_alt,
                                          size: 48,
                                          color: Colors.grey[400],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Aucun résultat enregistré',
                                          style: GoogleFonts.poppins(
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: _results.length,
                                    itemBuilder: (context, index) {
                                      final result = _results[index];
                                      return _buildResultCard(result);
                                    },
                                  ),
                      ] else ...[
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Nom de la course',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _locationController,
                          decoration: InputDecoration(
                            labelText: 'Lieu de départ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _distanceController,
                          decoration: InputDecoration(
                            labelText: 'Distance (km)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _weatherController,
                          decoration: InputDecoration(
                            labelText: 'Conditions météo',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          title: const Text('Date'),
                          subtitle: Text(
                            DateFormat('dd/MM/yyyy').format(_selectedDate),
                          ),
                          trailing: const Icon(Icons.calendar_today),
                          onTap: _selectDate,
                        ),
                        ListTile(
                          title: const Text('Heure'),
                          subtitle: Text(
                            '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                          ),
                          trailing: const Icon(Icons.access_time),
                          onTap: _selectTime,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Fermer'),
                  ),
                  if (widget.isEditing) ...[
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _updateRace,
                      child: const Text('Enregistrer'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(RaceResult result) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.teal.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  '#${result.position}',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: AppColors.teal,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pigeon ID: ${result.pigeonId}',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Vitesse: ${result.speed.toStringAsFixed(2)} km/h',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateFormat('HH:mm').format(result.arrivalTime),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${result.flightTime.inHours}:${(result.flightTime.inMinutes % 60).toString().padLeft(2, '0')}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _updateRace() async {
    try {
      final raceDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final updatedRace = widget.race.copyWith(
        name: _nameController.text.trim(),
        date: raceDateTime,
        departureLocation: _locationController.text.trim(),
        distance: double.parse(_distanceController.text.trim()),
        weatherConditions: _weatherController.text.trim(),
        updatedAt: DateTime.now(),
      );

      await DatabaseService.updateRace(updatedRace);
      Navigator.pop(context);
      widget.onUpdated?.call();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${updatedRace.name} a été mise à jour')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _showAddResultDialog() {
    showDialog(
      context: context,
      builder: (context) => AddRaceResultDialog(
        raceId: widget.race.id,
        onResultAdded: _loadResults,
      ),
    );
  }
}
