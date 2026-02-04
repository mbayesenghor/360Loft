import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/pigeon.dart';
import '../services/database_service.dart';
import '../screens/pigeon_details_screen.dart';
import '../theme/app_colors.dart';
import '../utils/image_provider_helper.dart';

class PigeonCard extends StatelessWidget {
  final Pigeon pigeon;
  final VoidCallback onUpdated;

  const PigeonCard({
    super.key,
    required this.pigeon,
    required this.onUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _lifeStatusColor(pigeon.lifeStatus);
    final displayName = (pigeon.name == null || pigeon.name!.trim().isEmpty)
        ? pigeon.ringNumber
        : pigeon.name!;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showPigeonDetails(context),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: pigeon.gender == 'Mâle' 
                      ? AppColors.navy.withOpacity(0.10)
                      : AppColors.teal.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: CircleAvatar(
                  backgroundColor: Colors.transparent,
                  backgroundImage: imageProviderFromPath(pigeon.imagePath),
                  child: pigeon.imagePath != null
                      ? null
                      : Icon(
                          pigeon.gender == 'Mâle'
                              ? Icons.male
                              : pigeon.gender == 'Femelle'
                                  ? Icons.female
                                  : Icons.help_outline,
                          color: pigeon.gender == 'Mâle'
                              ? AppColors.navy
                              : AppColors.teal,
                          size: 30,
                        ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          displayName,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            pigeon.lifeStatus,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Bague: ${pigeon.ringNumber} (${pigeon.ringYear})',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${pigeon.breed} • ${pigeon.color}',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          pigeon.age == null ? '—' : '${pigeon.age} ans',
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
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      _editPigeon(context);
                      break;
                    case 'toggle':
                      _toggleActiveStatus(context);
                      break;
                    case 'delete':
                      _deletePigeon(context);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Modifier'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'toggle',
                    child: Row(
                      children: [
                        Icon(pigeon.isActive ? Icons.pause : Icons.play_arrow),
                        const SizedBox(width: 8),
                        Text(pigeon.isActive ? 'Désactiver' : 'Activer'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: AppColors.danger),
                        SizedBox(width: 8),
                        Text('Supprimer', style: TextStyle(color: AppColors.danger)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPigeonDetails(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PigeonDetailsScreen(
          pigeon: pigeon,
          onUpdated: onUpdated,
        ),
      ),
    );
  }

  void _editPigeon(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PigeonDetailsScreen(
          pigeon: pigeon,
          startEditing: true,
          onUpdated: onUpdated,
        ),
      ),
    );
  }

  void _toggleActiveStatus(BuildContext context) async {
    try {
      final nextIsActive = !pigeon.isActive;
      final updatedPigeon = pigeon.copyWith(
        isActive: nextIsActive,
        lifeStatus: nextIsActive ? 'Vivant' : 'Perdu',
        updatedAt: DateTime.now(),
      );
      
      await DatabaseService.updatePigeon(updatedPigeon);
      onUpdated();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            nextIsActive ? 'Pigeon activé (Vivant)' : 'Pigeon désactivé (Perdu)',
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  Color _lifeStatusColor(String status) {
    switch (status) {
      case 'Vivant':
        return AppColors.success;
      case 'Mort':
        return AppColors.danger;
      case 'Vendu':
        return AppColors.warning;
      case 'Perdu':
        return AppColors.textMuted;
      default:
        return AppColors.textMuted;
    }
  }

  void _deletePigeon(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le pigeon'),
        content: Text('Êtes-vous sûr de vouloir supprimer ${pigeon.name ?? pigeon.ringNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await DatabaseService.deletePigeon(pigeon.id);
                Navigator.pop(context);
                onUpdated();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${pigeon.name} a été supprimé')),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Erreur: $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
