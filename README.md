# Annuaire Urgence CPC (Android, hors ligne)

Application Android pour les pompiers : annuaire des numéros d'urgence des Centres de Protection Civile (ONPC), du CONIS et des GSPM de Côte d'Ivoire.

## Fonctions

- Annuaire hors ligne : 46 CPC, CONIS, GSPM (fichier Excel ONPC v2)
- Appel direct des numéros
- Envoi de la position GPS par SMS ou WhatsApp (bouton rouge « SOS position »)
- 5 centres favoris maximum
- Recherche par ville ou localité
- Conduites à tenir : accident, incendie, malaise

## Obtenir l'APK (sans rien installer)

1. Déposez tous ces fichiers dans un dépôt GitHub (branche `main`).
2. Ouvrez l'onglet **Actions** : la construction « Construire l'APK Android » démarre seule (5 à 10 minutes, attendez la coche verte).
3. Téléchargez `app-release.apk` dans **Releases** (page d'accueil du dépôt) ou dans **Artifacts** en bas de la page de l'exécution.
4. Sur le téléphone, ouvrez l'APK et autorisez l'installation depuis cette source.

## Mettre à jour les numéros

Modifiez `lib/data.dart` (une ligne par centre) : un nouvel APK est construit automatiquement.
