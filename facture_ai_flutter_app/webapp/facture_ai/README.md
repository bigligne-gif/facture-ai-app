# 🧾 FactureAI - Scanner de Factures par IA

Application Flutter Android pour scanner et calculer automatiquement les totaux des factures manuscrites ou imprimées grâce à GPT-4 Vision.

## ✨ Fonctionnalités

- 📸 **Scanner** - Prend une photo ou importe depuis la galerie
- 🤖 **IA GPT-4 Vision** - Lit et comprend les factures manuscrites ET imprimées
- 🧮 **Calcul automatique** - Prix × Quantité pour chaque ligne
- 💰 **Total global** - Somme de tous les articles
- 📋 **Tableau récapitulatif** - Vue détaillée avec statistiques
- 📋 **Export** - Copier les résultats dans le presse-papiers
- 🌍 **Multi-langues** - Darija, Arabe, Français, Anglais

## 🚀 Installation

### Prérequis
- Flutter SDK 3.x
- Android Studio
- Clé API OpenAI (avec accès GPT-4)

### Étapes

```bash
# 1. Cloner le projet
git clone <url>
cd facture_ai

# 2. Installer les dépendances
flutter pub get

# 3. Lancer sur un appareil
flutter run

# 4. Build APK
flutter build apk --release
```

### Configuration de la clé API

1. Ouvrir l'app
2. Aller dans **Paramètres** (icône ⚙️)
3. Entrer votre clé API OpenAI (sk-...)
4. Sauvegarder

## 📁 Structure du Projet

```
lib/
├── main.dart              # Point d'entrée + Splash Screen
├── screens/
│   ├── home_screen.dart   # Écran principal (scanner)
│   ├── result_screen.dart # Résultats et tableau
│   └── settings_screen.dart # Configuration clé API
├── services/
│   └── openai_service.dart # Service GPT-4 Vision
└── models/
    └── facture_item.dart   # Modèles de données
```

## 🔧 Stack Technique

| Technologie | Usage |
|-------------|-------|
| Flutter 3.x | Framework UI |
| GPT-4o Vision | Analyse IA des factures |
| image_picker | Caméra & galerie |
| shared_preferences | Stockage local clé API |
| google_fonts | Typographie Poppins |
| animate_do | Animations UI |

## 💡 Utilisation

1. **Ouvrir l'app** → Splash screen animé
2. **Scanner** → Bouton Caméra ou Galerie
3. **Analyser** → Bouton "Analyser la Facture"
4. **Résultats** → Tableau avec prix × quantité et total
5. **Copier** → Exporter les résultats

## ⚠️ Remarques

- Nécessite une connexion internet pour l'analyse IA
- La qualité de l'image impacte la précision
- Photos bien éclairées = meilleurs résultats
- Coût: ~$0.01-0.05 par analyse (selon OpenAI pricing)

## 📄 Licence

MIT License - Utilisation libre
