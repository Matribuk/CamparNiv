# Livraison avec fastlane

Lancer les lanes avec `bundle exec fastlane <lane>`. Les lanes qui envoient quelque chose à Apple sont lancées uniquement par Antonin.

## Prérequis

1. `make setup` (ou `bundle install`) installe fastlane.
2. Copier à la main `fastlane/AuthKey.json` (clé API App Store Connect, format JSON, transmis aux actions par `api_key_path`). Le gabarit est `fastlane/AuthKey.json.example`. Le fichier est ignoré par git : ne jamais le commiter, ne jamais l'afficher. Un hook et la CI refusent les secrets.
3. Pour tout envoi, fastlane demande une confirmation. Définir `CAMPARNIV_CONFIRM=1` la supprime (usage non interactif).

## Lanes

| Lane | Rôle | Envoie quelque chose à Apple ? |
|---|---|---|
| `tests` | Tests unitaires et d'intégration (schéma `CamparNivUnitTests`). Simulateur modifiable avec `CAMPARNIV_SIM`. | Non |
| `screenshots` | Cinq scènes en français et en anglais sur iPhone 18 Pro Max (1320 × 2868), iPhone 18 Pro (1206 × 2622) et iPad Pro 13 pouces (2064 × 2752) : 15 captures par langue dans `fastlane/screenshots/<langue>/`. Échoue si une scène manque, puis écrit les copies réduites du README (`screenshots/`) et du site (`docs/img/`). Réglages : `fastlane/Snapfile`. | Non |
| `current_build` | Affiche le dernier numéro de build TestFlight. | Non (lecture) |
| `beta` | Numéro de build = dernier TestFlight + 1, compile, signe, envoie sur TestFlight (testeurs internes, sans attendre le traitement). | Oui |
| `upload_metadata` | Textes de la fiche (`fastlane/metadata`), en brouillon. Ni binaire, ni captures, pas de soumission. | Oui |
| `upload_screenshots` | Captures de `fastlane/screenshots`, qui remplacent les existantes. Pas de soumission. | Oui |
| `soumettre` | Soumet à la review une version déjà préparée. Publication manuelle après acceptation. | Oui |

## Ordre de publication

1. `tests`, puis `screenshots`.
2. Créer la version dans App Store Connect (les lanes écrivent dans un brouillon, elles ne le créent pas).
3. `upload_metadata`, puis `upload_screenshots`.
4. `beta`, vérifier le build avec `current_build`, le tester sur TestFlight.
5. Attacher le build à la version dans App Store Connect, relire la fiche.
6. `soumettre`, puis publier manuellement après acceptation.
