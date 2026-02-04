# 360 Loft - Application de Gestion de Colombier

## Description

360 Loft est une application mobile Flutter complète pour la gestion de colombier. Elle permet aux éleveurs de pigeons de gérer efficacement leur élevage, suivre les performances des pigeons lors des courses, et analyser les statistiques de performance.

## Fonctionnalités

### 🏠 Gestion des Pigeons
- Ajout, modification et suppression de pigeons
- Suivi des informations détaillées (numéro de bague, nom, sexe, date de naissance, couleur, race)
- Gestion du statut actif/inactif
- Suivi des relations familiales (père, mère, enfants)
- Ajout de photos et notes

### 🏃‍♂️ Gestion des Courses
- Création et gestion des courses de pigeons
- Enregistrement des résultats de course
- Suivi des performances (position, vitesse, temps de vol)
- Gestion des conditions météo et distances

### 📊 Statistiques et Analyses
- Statistiques générales du colombier
- Répartition par sexe et par âge
- Analyse des performances des courses
- Graphiques et visualisations

### ⚙️ Paramètres
- Configuration du colombier et de l'éleveur
- Préférences de notification
- Sauvegarde et restauration des données
- Mode sombre

## Architecture Technique

### Structure du Projet
```
lib/
├── main.dart                 # Point d'entrée de l'application
├── models/                   # Modèles de données
│   ├── pigeon.dart          # Modèle Pigeon
│   └── race.dart            # Modèle Race et RaceResult
├── screens/                  # Écrans principaux
│   ├── home_screen.dart     # Écran d'accueil
│   ├── pigeons_screen.dart  # Gestion des pigeons
│   ├── races_screen.dart    # Gestion des courses
│   ├── statistics_screen.dart # Statistiques
│   └── settings_screen.dart # Paramètres
├── widgets/                  # Widgets réutilisables
│   ├── pigeon_card.dart     # Carte pigeon
│   ├── race_card.dart       # Carte course
│   ├── add_pigeon_dialog.dart # Dialogue d'ajout
│   ├── add_race_dialog.dart   # Dialogue d'ajout course
│   ├── pigeon_details_dialog.dart # Détails pigeon
│   ├── race_details_dialog.dart   # Détails course
│   └── add_race_result_dialog.dart # Ajout résultat
├── services/                 # Services et logique métier
│   └── database_service.dart # Service de base de données
└── utils/                    # Utilitaires
```

### Technologies Utilisées
- **Flutter**: Framework de développement multiplateforme
- **Dart**: Langage de programmation
- **SQLite**: Base de données locale (via sqflite)
- **Google Fonts**: Typographie
- **SharedPreferences**: Stockage des préférences
- **UUID**: Génération d'identifiants uniques
- **Intl**: Internationalisation et formatage des dates

### Base de Données
L'application utilise une base de données SQLite locale avec les tables suivantes :
- `pigeons`: Informations sur les pigeons
- `races`: Informations sur les courses
- `race_results`: Résultats des courses

## Installation

### Prérequis
- Flutter SDK (version 3.10.0 ou supérieure)
- Dart SDK
- Android Studio / VS Code avec extensions Flutter

### Étapes d'Installation
1. Clonez le repository :
```bash
git clone [repository-url]
cd windsurf-project
```

2. Installez les dépendances :
```bash
flutter pub get
```

3. Lancez l'application :
```bash
flutter run
```

## Utilisation

### Première Utilisation
1. Lancez l'application
2. Configurez votre colombier dans les paramètres
3. Ajoutez vos pigeons via l'onglet "Pigeons"
4. Créez des courses via l'onglet "Courses"
5. Enregistrez les résultats des courses
6. Consultez les statistiques dans l'onglet correspondant

### Navigation
L'application utilise une barre de navigation inférieure avec 5 sections :
- **Accueil**: Vue d'ensemble et statistiques rapides
- **Pigeons**: Gestion complète du cheptel
- **Courses**: Organisation et suivi des compétitions
- **Statistiques**: Analyses détaillées des performances
- **Paramètres**: Configuration de l'application

## Développement

### Contribuer
1. Fork le projet
2. Créer une branche de fonctionnalité
3. Implémenter les modifications
4. Tester l'application
5. Soumettre une pull request

### Tests
```bash
flutter test
```

### Build pour Production
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## License

Ce projet est sous licence [MIT License](LICENSE).

## Support

Pour toute question ou suggestion, veuillez contacter le support technique.

---

**360 Loft** - La solution moderne pour la gestion de votre colombier 🕊️
