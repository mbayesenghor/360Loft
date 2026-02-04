import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../models/race.dart';
import '../services/database_service.dart';

class AddRaceResultDialog extends StatefulWidget {
  final String raceId;
  final VoidCallback onResultAdded;

  const AddRaceResultDialog({
    super.key,
    required this.raceId,
    required this.onResultAdded,
  });

  @override
  State<AddRaceResultDialog> createState() => _AddRaceResultDialogState();
}

class _AddRaceResultDialogState extends State<AddRaceResultDialog> {
  final _formKey = GlobalKey<FormState>();
  final _pigeonIdController = TextEditingController();
  final _positionController = TextEditingController();
  final _arrivalTimeController = TextEditingController();
  final _speedController = TextEditingController();
  final _notesController = TextEditingController();

  TimeOfDay _selectedTime = const TimeOfDay(hour: 12, minute: 0);

  @override
  void dispose() {
    _pigeonIdController.dispose();
    _positionController.dispose();
    _arrivalTimeController.dispose();
    _speedController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: const BoxConstraints(maxHeight: 500),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ajouter un résultat',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _pigeonIdController,
                          decoration: InputDecoration(
                            labelText: 'ID du pigeon',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer l\'ID du pigeon';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _positionController,
                          decoration: InputDecoration(
                            labelText: 'Position',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer une position';
                            }
                            if (int.tryParse(value) == null) {
                              return 'Veuillez entrer un nombre valide';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          title: const Text('Heure d\'arrivée'),
                          subtitle: Text(
                            '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                          ),
                          trailing: const Icon(Icons.access_time),
                          onTap: _selectTime,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _speedController,
                          decoration: InputDecoration(
                            labelText: 'Vitesse (km/h)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Veuillez entrer une vitesse';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Veuillez entrer un nombre valide';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _notesController,
                          decoration: InputDecoration(
                            labelText: 'Notes (optionnel)',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          maxLines: 3,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Annuler'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _addResult,
                    child: const Text('Ajouter'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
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

  Future<void> _addResult() async {
    if (_formKey.currentState!.validate()) {
      try {
        final now = DateTime.now();
        final arrivalTime = DateTime(
          now.year,
          now.month,
          now.day,
          _selectedTime.hour,
          _selectedTime.minute,
        );

        final result = RaceResult(
          id: const Uuid().v4(),
          raceId: widget.raceId,
          pigeonId: _pigeonIdController.text.trim(),
          position: int.parse(_positionController.text.trim()),
          arrivalTime: arrivalTime,
          flightTime: Duration(hours: _selectedTime.hour, minutes: _selectedTime.minute),
          speed: double.parse(_speedController.text.trim()),
          notes: _notesController.text.trim().isEmpty 
              ? null 
              : _notesController.text.trim(),
        );

        await DatabaseService.insertRaceResult(result);
        Navigator.pop(context);
        widget.onResultAdded();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Résultat ajouté')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }
}
