# Covoiturage étudiant

Interface Flutter pour Android inspirée du [TP Blockchain, branche AL2](https://github.com/n3ominer/smart-contract-app/tree/AL2). Les deux onglets partagent un service en mémoire. Les données sont réinitialisées à chaque redémarrage de l’application.

## Lancement

Avec Flutter 3.50, le SDK Android et un téléphone ou émulateur disponible, exécuter depuis ce dossier :

```sh
flutter pub get
flutter run
```

Dans **Trajets**, réserver une place sur un trajet de démonstration et vérifier le total avec caution. Dans **Publier**, saisir les villes, une date future, le nombre de places, le prix et la caution en ETH. Le trajet apparaît dans la liste avec la mention « Votre trajet ». Le conducteur ne peut pas réserver son propre trajet.

## Intégration Sepolia à venir

Aucun compte ni transfert de fonds en mode démo. Le fichier `assets/abi/carpooling.json` décrit les fonctions et événements actuels de `../Carpooling.sol`. Le remplacer par l’ABI exportée depuis Remix après modification du contrat.

Pour brancher le contrat, remplacer `DemoRideService` dans `lib/screens/home_screen.dart` par un service asynchrone utilisant web3dart. Lire les identifiants de 1 à `rideCount`, puis appeler `getRide` et `getBookingStatus`. Convertir la date de départ en secondes Unix pour `createRide`. Envoyer `fareWei + depositWei` avec `bookSeat` et actualiser les données après confirmation de la transaction. Ne jamais versionner de clé privée.

## Vérification

```sh
flutter analyze
flutter test
```
