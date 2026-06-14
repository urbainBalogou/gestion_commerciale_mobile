# Commerce Mobile

Application Flutter mobile placee a la meme racine que le projet web Laravel.

## Positionnement

Premiere version mobile concentree sur:

- la vente
- le suivi des ventes
- l'encaissement
- les statistiques commerciales

L'authentification mobile n'est pas encore implemente. Le backend web pourra creer les comptes plus tard; l'application est deja structuree pour brancher cette couche ensuite.

## Architecture

Le projet suit une organisation feature-first avec GetX:

```text
lib/
  app/
    bindings/
    routes/
  core/
    config/
    network/
    theme/
    utils/
    widgets/
  features/
    home/
    dashboard/
    catalog/
    sales/
```

## API branchee

Base attendue:

```text
http://127.0.0.1:8000/api/mobile/v1
```

Endpoints utilises:

- `GET /statistics/dashboard`
- `GET /catalog/products`
- `GET /catalog/clients`
- `GET /sales`
- `GET /sales/{id}`
- `POST /sales`
- `POST /sales/{id}/payments`

## Configuration

Le point d'entree API est configurable via `--dart-define`:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/mobile/v1
```

Notes utiles:

- iOS simulator: `http://127.0.0.1:8000/...` fonctionne generalement si le serveur tourne sur la machine.
- Android emulator: prefere `http://10.0.2.2:8000/api/mobile/v1`.
- appareil physique: utiliser l'IP reseau locale de la machine qui sert Laravel.

## Ecrans livres

- `Dashboard`: chiffres cles, paiements, top produits, alertes stock, dernieres ventes
- `Ventes`: recherche, filtre statut, consultation des factures
- `Catalogue`: produits vendables et clients
- `Nouvelle vente`: vente anonyme ou avec client, panier, remise, validation
- `Detail vente`: recapitulatif, lignes facture, paiements, ajout d'encaissement

## Commandes

Depuis le dossier `gestion_commerciale_mobile`:

```bash
/Users/air/development/flutter/bin/flutter pub get
/Users/air/development/flutter/bin/flutter analyze
/Users/air/development/flutter/bin/flutter test
```
