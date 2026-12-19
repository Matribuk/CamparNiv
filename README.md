# CamparNiv

Application iOS et iPadOS qui indique la hauteur de cale à prévoir pour chaque roue de votre camping-car, à partir de l'inclinaison mesurée par l'appareil posé à plat dans le véhicule.

[![CI](https://github.com/Matribuk/CamparNiv/actions/workflows/ci.yml/badge.svg)](https://github.com/Matribuk/CamparNiv/actions/workflows/ci.yml)
![Plateforme](https://img.shields.io/badge/plateforme-iOS%20%7C%20iPadOS-lightgrey)
![iOS 17+](https://img.shields.io/badge/iOS-17%2B-blue)

---

## Aperçu

<p>
  <a href="screenshots/iphone-1.png"><img src="screenshots/iphone-1.png" width="180" alt="Calage"></a>
  <a href="screenshots/iphone-2.png"><img src="screenshots/iphone-2.png" width="180" alt="À l'horizontale"></a>
  <a href="screenshots/iphone-3.png"><img src="screenshots/iphone-3.png" width="180" alt="Dimensions"></a>
  <a href="screenshots/iphone-4.png"><img src="screenshots/iphone-4.png" width="180" alt="Calibration"></a>
</p>

<p>
  <a href="screenshots/ipad-1.png"><img src="screenshots/ipad-1.png" width="370" alt="iPad"></a>
  <a href="screenshots/ipad-2.png"><img src="screenshots/ipad-2.png" width="370" alt="iPad, mode sombre"></a>
</p>

---

## Fonctionnement

L'iPhone ou l'iPad est posé à plat dans le véhicule, le haut de l'appareil tourné vers l'avant du véhicule. L'application mesure l'inclinaison et affiche, pour chaque roue, la hauteur de cale en centimètres, à partir de l'empattement et de la voie saisis. Une calibration permet de faire de la position habituelle de l'appareil la référence. Un bandeau signale lorsque le véhicule est de niveau.

Les valeurs sont indicatives : elles ne remplacent ni un niveau ni les vérifications de l'utilisateur.

---

## Stack

- SwiftUI pour l'interface, adaptative iPhone et iPad
- CoreMotion pour la lecture de l'inclinaison
- XcodeGen : le projet Xcode est décrit dans `project.yml`
- Swift Testing pour les tests unitaires et d'intégration
- XCUITest pour les tests d'interface et la génération des captures
- fastlane pour les captures, les builds et les envois à App Store Connect
- GitHub Actions pour l'intégration continue
- GitHub Pages pour le site (`docs/`)

---

## Architecture

```
CamparNiv/
├── App/         point d'entrée, écran d'avertissement au premier lancement
├── Model/       WheelHeights
├── Logic/       LevelingCalculator : calcul pur, sans interface ni capteur
├── Sensors/     MotionProviding (protocole), CoreMotionProvider, DemoMotionProvider,
│                MotionManager (filtre, décalages, calibration)
├── Views/       écrans SwiftUI
└── Resources/   catalogue d'images et de textes, manifeste de confidentialité, Info.plist
```

Le calcul des hauteurs est une fonction pure (`LevelingCalculator`), testée sans interface ni capteur. Le capteur est injecté via le protocole `MotionProviding` : l'application utilise `CoreMotionProvider` sur un appareil réel, et le mode démo sur simulateur.

**Mode démo.** Lancé avec les arguments suivants, l'application utilise des valeurs d'inclinaison fixes au lieu du capteur :

```
-demoMode 1 -demoPitch 1.8 -demoRoll -0.9
```

---

## Tests

- Tests unitaires du calcul, sur un tableau de valeurs de référence et sur des propriétés (hauteurs positives, minimum nul, symétrie des angles, effet de l'empattement).
- Tests d'intégration : capteur simulé, calibration, persistance des réglages, avertissement, localisation.
- Tests d'interface (iPhone et iPad, français et anglais) en mode démo.

L'essai sur un véhicule réel reste une vérification manuelle.

---

## Compilation

Prérequis : Xcode 26 ou plus récent (testé avec Xcode 27.1), Homebrew, Ruby avec Bundler.

```sh
make setup        # génération XcodeGen, bundle install, hooks Git, gitleaks
make build        # compilation pour le simulateur iPhone
make test         # tests unitaires et d'intégration
make uitest       # tests d'interface iPhone et iPad
make screenshots  # captures FR et EN sur trois appareils, puis copies pour le README et le site
make site         # sert docs/ en local pour relecture
```

---

## Confidentialité

CamparNiv ne collecte aucune donnée : pas de compte, pas de réseau, pas de traceur. Les réglages (dimensions du véhicule, calibration, acceptation de l'avertissement) restent sur l'appareil. La politique complète est publiée sur le site : [français](https://matribuk.github.io/CamparNiv/privacy.html), [English](https://matribuk.github.io/CamparNiv/en/privacy.html).

---

## Crédits

CamparNiv a été écrite par Jean-Louis Poncet et Antonin Leprest. Éditée par LEPREST.

---

## Licence

CamparNiv n'est pas un logiciel open source : le code, les textes et les visuels sont protégés, tous droits réservés (licence propriétaire `LicenseRef-CamparNiv-Proprietary`). Le dépôt est public à titre de consultation uniquement : aucune licence d'utilisation, de copie, de modification ni de redistribution n'est accordée.

---

## Liens

- Site : [matribuk.github.io/CamparNiv](https://matribuk.github.io/CamparNiv/)
- Confidentialité : [privacy.html](https://matribuk.github.io/CamparNiv/privacy.html)
- Mentions légales : [legal.html](https://matribuk.github.io/CamparNiv/legal.html)
<!-- Lien App Store : ajouté après publication -->
