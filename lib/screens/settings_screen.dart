import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  String _loftName = 'Mon Colombier';
  String _breederName = 'Éleveur';
  String _address = '';
  String _phone = '';
  String _email = '';
  String _licenseNumber = '';
  String _federation = '';
  String _city = '';
  String _country = '';
  String _latitude = '';
  String _longitude = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _darkModeEnabled = prefs.getBool('dark_mode_enabled') ?? false;
      _loftName = prefs.getString('loft_name') ?? 'Mon Colombier';
      _breederName = prefs.getString('breeder_name') ?? 'Éleveur';
      _address = prefs.getString('loft_address') ?? '';
      _phone = prefs.getString('loft_phone') ?? '';
      _email = prefs.getString('loft_email') ?? '';
      _licenseNumber = prefs.getString('loft_license_number') ?? '';
      _federation = prefs.getString('loft_federation') ?? '';
      _city = prefs.getString('loft_city') ?? '';
      _country = prefs.getString('loft_country') ?? '';
      _latitude = prefs.getString('loft_latitude') ?? '';
      _longitude = prefs.getString('loft_longitude') ?? '';
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Informations du colombier',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.home),
                    title: const Text('Nom du colombier'),
                    subtitle: Text(_loftName),
                    trailing: const Icon(Icons.edit),
                    onTap: _editLoftName,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.person),
                    title: const Text('Nom de l\'éleveur'),
                    subtitle: Text(_breederName),
                    trailing: const Icon(Icons.edit),
                    onTap: _editBreederName,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: const Text('Adresse'),
                    subtitle: Text(_address.isEmpty ? 'Non renseigné' : _address),
                    trailing: const Icon(Icons.edit),
                    onTap: _editAddress,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.phone_outlined),
                    title: const Text('Téléphone'),
                    subtitle: Text(_phone.isEmpty ? 'Non renseigné' : _phone),
                    trailing: const Icon(Icons.edit),
                    onTap: _editPhone,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.email_outlined),
                    title: const Text('Email'),
                    subtitle: Text(_email.isEmpty ? 'Non renseigné' : _email),
                    trailing: const Icon(Icons.edit),
                    onTap: _editEmail,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: const Text('N° licence'),
                    subtitle: Text(
                      _licenseNumber.isEmpty ? 'Non renseigné' : _licenseNumber,
                    ),
                    trailing: const Icon(Icons.edit),
                    onTap: _editLicenseNumber,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.account_balance_outlined),
                    title: const Text('Fédération'),
                    subtitle: Text(_federation.isEmpty ? 'Non renseigné' : _federation),
                    trailing: const Icon(Icons.edit),
                    onTap: _editFederation,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.location_city_outlined),
                    title: const Text('Ville'),
                    subtitle: Text(_city.isEmpty ? 'Non renseigné' : _city),
                    trailing: const Icon(Icons.edit),
                    onTap: _editCity,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.public_outlined),
                    title: const Text('Pays'),
                    subtitle: Text(_country.isEmpty ? 'Non renseigné' : _country),
                    trailing: const Icon(Icons.edit),
                    onTap: _editCountry,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.my_location_outlined),
                    title: const Text('Coordonnées (latitude)'),
                    subtitle: Text(_latitude.isEmpty ? 'Non renseigné' : _latitude),
                    trailing: const Icon(Icons.edit),
                    onTap: _editLatitude,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.my_location_outlined),
                    title: const Text('Coordonnées (longitude)'),
                    subtitle: Text(_longitude.isEmpty ? 'Non renseigné' : _longitude),
                    trailing: const Icon(Icons.edit),
                    onTap: _editLongitude,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Préférences',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications),
                    title: const Text('Notifications'),
                    subtitle: const Text('Recevoir des notifications pour les courses'),
                    value: _notificationsEnabled,
                    onChanged: (value) {
                      setState(() {
                        _notificationsEnabled = value;
                        _saveSetting('notifications_enabled', value);
                      });
                    },
                  ),
                  const Divider(),
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode),
                    title: const Text('Mode sombre'),
                    subtitle: const Text('Activer le thème sombre'),
                    value: _darkModeEnabled,
                    onChanged: (value) {
                      setState(() {
                        _darkModeEnabled = value;
                        _saveSetting('dark_mode_enabled', value);
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Données',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.backup),
                    title: const Text('Sauvegarder les données'),
                    subtitle: const Text('Exporter toutes les données'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: _showBackupDialog,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.restore),
                    title: const Text('Restaurer les données'),
                    subtitle: const Text('Importer des données sauvegardées'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: _showRestoreDialog,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.delete_forever, color: Colors.red),
                    title: const Text('Effacer toutes les données', style: TextStyle(color: Colors.red)),
                    subtitle: const Text('Cette action est irréversible', style: TextStyle(color: Colors.red)),
                    trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red),
                    onTap: _showClearDataDialog,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'À propos',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.info),
                    title: const Text('Version'),
                    subtitle: const Text('1.0.0'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.help),
                    title: const Text('Aide'),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: _showHelpDialog,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _editAddress() {
    final controller = TextEditingController(text: _address);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adresse'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Adresse du colombier',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _address = controller.text;
                _saveSetting('loft_address', _address);
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _editPhone() {
    final controller = TextEditingController(text: _phone);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Téléphone'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Téléphone',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _phone = controller.text;
                _saveSetting('loft_phone', _phone);
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _editEmail() {
    final controller = TextEditingController(text: _email);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Email'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Email',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _email = controller.text;
                _saveSetting('loft_email', _email);
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _editLicenseNumber() {
    final controller = TextEditingController(text: _licenseNumber);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('N° licence'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'N° licence',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _licenseNumber = controller.text;
                _saveSetting('loft_license_number', _licenseNumber);
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _editFederation() {
    final controller = TextEditingController(text: _federation);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Fédération'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Fédération',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _federation = controller.text;
                _saveSetting('loft_federation', _federation);
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _editCity() {
    final controller = TextEditingController(text: _city);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ville'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Ville',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _city = controller.text;
                _saveSetting('loft_city', _city);
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _editCountry() {
    final controller = TextEditingController(text: _country);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pays'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Pays',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _country = controller.text;
                _saveSetting('loft_country', _country);
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _editLatitude() {
    final controller = TextEditingController(text: _latitude);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Latitude'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Ex: 48.8566',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _latitude = controller.text;
                _saveSetting('loft_latitude', _latitude);
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _editLongitude() {
    final controller = TextEditingController(text: _longitude);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Longitude'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Ex: 2.3522',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _longitude = controller.text;
                _saveSetting('loft_longitude', _longitude);
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _editLoftName() {
    final controller = TextEditingController(text: _loftName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nom du colombier'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Entrez le nom du colombier',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _loftName = controller.text;
                _saveSetting('loft_name', _loftName);
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _editBreederName() {
    final controller = TextEditingController(text: _breederName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nom de l\'éleveur'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Entrez votre nom',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _breederName = controller.text;
                _saveSetting('breeder_name', _breederName);
              });
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _showBackupDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sauvegarder les données'),
        content: const Text('Cette fonctionnalité sera disponible dans une prochaine version.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showRestoreDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restaurer les données'),
        content: const Text('Cette fonctionnalité sera disponible dans une prochaine version.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Effacer toutes les données'),
        content: const Text('Êtes-vous sûr de vouloir effacer toutes les données? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cette fonctionnalité sera disponible dans une prochaine version.')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Effacer'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Aide'),
        content: const Text(
          '360 Loft est une application de gestion de colombier.\n\n'
          'Fonctionnalités principales:\n'
          '• Gestion des pigeons\n'
          '• Suivi des courses\n'
          '• Statistiques de performance\n'
          '• Sauvegarde des données\n\n'
          'Pour plus d\'informations, contactez le support.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
