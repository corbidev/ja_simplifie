# Plan d’implémentation — Supervision PHP — JEUX ASSEMBLÉES 2026

**Dépôt cible :** `corbidev/ja_simplifie` — branche `main`  
**Spécification :** `instructions/CADRAGE_JEUX_ASSEMBLEES_2026_v3.md`  
**Prototype :** `supervision-passerelle-reset-selectif (1).html`  
**Statut :** plan proposé. Aucune modification du code applicatif n’est autorisée avant validation du plan et de chaque sous-étape.

## 1. Objectif et périmètre

Intégrer la supervision issue du prototype dans le site PHP existant. Toutes les commandes doivent modifier les JSON du serveur et leurs effets doivent être visibles sur le tableau de bord et les quatre portes Stargate, sans rechargement complet.

Le projet conserve quatre équipes, quatre portes indépendantes, PHP natif et les six JSON existants. Aucune base de données ni framework supplémentaire n’est prévu.

`messages.json` contient les messages envoyés aux équipes et l’état de fermeture par destinataire. Ce fichier n’est pas un journal technique. Le cadrage V3 fixe une synchronisation des trois pages fonctionnelles toutes les **5 secondes** ; cette fréquence est retenue.

## 2. Sources de vérité et configuration

Les six fichiers JSON sont la source de vérité :
- `data/equipe-1.json` à `data/equipe-4.json` : configuration d’équipe, dont `annee_attendue`, `code_final`, `phrase_finale` et `parametres`.
- `data/suivi-partie.json` : état de partie, horodatages, chronométrage, tentatives, portes et résolution.
- `data/messages.json` : messages et fermeture indépendante par destinataire.

Les valeurs actuellement nulles ne seront jamais remplacées par des constantes inventées. `reference_historique.annee_mentionnee_dans_le_cadrage` ne remplace pas `annee_attendue`. Si une valeur nécessaire est absente, l’opération concernée doit être refusée proprement, sans écriture partielle. La durée initiale doit être lue dans le JSON de paramétrage ; son emplacement exact reste à confirmer. Les codes et phrases définitifs doivent provenir des JSON configurés, jamais des anciennes séquences ou phrases génériques du HTML.

## 3. Architecture cible

- Pages PHP sous `public/`, protégées par l’authentification centralisée existante.
- API sous `public/api/` pour les commandes et la lecture synchronisée.
- Service métier et persistance JSON centralisés dans `src/Supervision.php`.
- Textes applicatifs centralisés dans `src/ConstantesSupervision.php`.
- Identité déterminée exclusivement depuis la session.
- Écritures JSON verrouillées et atomiques lorsque le système de fichiers le permet.
- Codes, années attendues et phrases non révélées conservés côté serveur.
- Contrôles de progression effectués côté serveur, y compris pendant une pause et après la fin.
- Chronométrage calculé à partir des horodatages persistés, jamais depuis un compteur navigateur.

## 4. Fichiers à créer

| Fichier | Responsabilité |
|---|---|
| `src/Supervision.php` | Lecture/validation/écriture JSON, règles de partie, chronométrage, validations, messages, archivage et réinitialisation. |
| `src/ConstantesSupervision.php` | Libellés, messages de succès et erreurs de l’interface et des API. |
| `public/supervision.php` | Interface de supervision issue du prototype, réservée à l’administrateur. |
| `public/api/supervision.php` | Endpoint POST protégé pour les commandes de supervision. |
| `public/api/etat-partie.php` | Endpoint GET en lecture seule, filtré selon le rôle. |
| `public/assets/css/supervision.css` | Styles de la supervision extraits/adaptés du prototype. |
| `public/assets/js/supervision.js` | Interactions, appels API et synchronisation de la supervision. |
| `public/porte-des-etoiles.php` | Page de jeu utilisant l’équipe déterminée par la session. |
| `public/assets/js/porte-des-etoiles.js` | Sélection/soumission des symboles, résultats, messages et synchronisation. |
| `public/assets/css/porte-des-etoiles.css` | Styles spécifiques si leur extraction est nécessaire. |

La page Stargate réutilisera `instructions/Stargate_V81_jambes_blanches_cables_genoux.html`. La scène 3D, les objets, matériaux, symboles, console, animations, effets sonores, robot, explosion, blocage, réparation et responsive doivent être préservés autant que possible. Les animations ne seront pas réécrites pour faciliter l’intégration.

## 5. Fichiers existants à modifier

| Fichier | Modification prévue |
|---|---|
| `public/tableau-de-bord.php` | Conserver l’accès et le rendu ; permettre le chargement dynamique sans exposer de données sensibles. |
| `public/assets/js/tableau-de-bord.js` | Appeler l’API toutes les cinq secondes et mettre à jour l’interface sans rechargement. |
| `public/assets/css/tableau-de-bord.css` | Seulement si un nouvel état dynamique nécessite un style absent. |
| `src/Authentification.php` | Uniquement si l’inspection démontre qu’un contrôle existant ne couvre pas une page/API. Toute modification sera détaillée et validée avant codage. |

Aucune modification prévue pour `.env`, `env.example`, `public/login.php`, `public/index.php` ou les ressources de connexion. `.env` ne sera ni affiché ni modifié.

## 6. Règles métier

### Cycle de vie
États : `En attente`, `En cours`, `En pause`, `Terminée`.
- Seul l’administrateur démarre, met en pause, reprend ou arrête.
- La pause suspend les compteurs et bloque côté serveur toute progression ; les pages et messages restent consultables et les notifications peuvent être fermées.
- La reprise exclut la durée de pause.
- Le compte à rebours continue en négatif après zéro ; zéro ne termine pas la partie.
- L’arrêt manuel confirmé ou la validation correcte des quatre années termine définitivement la partie.
- Une partie terminée ne reprend pas ; une réinitialisation est nécessaire.
- Les temps de résolution excluent les pauses.

### Portes et codes
- Chaque équipe agit uniquement sur sa porte.
- Le code final comporte cinq symboles et est vérifié côté serveur.
- Les séquences incomplètes et les symboles répétés sont rejetés et ne comptent pas comme tentative.
- Une tentative correspond à la validation d’une séquence complète.
- Les trois résultats du cadrage sont conservés : code correct ; cinq bons symboles dans le mauvais ordre ; combinaison incorrecte.
- Les codes ne sont jamais transmis au navigateur.
- La supervision ne peut ni ouvrir manuellement une porte ni valider un code Stargate.

### Validation de l’année
Le superviseur saisit l’année annoncée oralement. Le serveur compare à `annee_attendue` dans le JSON de l’équipe.
- Mauvaise année : erreur visuelle, correction et nouvelle validation possibles.
- Bonne année : validation définitive jusqu’à la réinitialisation ; instant et temps de résolution enregistrés.
- Refus si partie non en cours, équipe déjà résolue ou année attendue absente/invalide.

### Messages
- Envoi à une ou plusieurs équipes.
- Persistance dans `messages.json`.
- Fermeture indépendante par destinataire.
- Texte affiché comme texte brut.
- Historique consultable par la supervision après la fin.
- La limite de 500 caractères vient du prototype et devra être confirmée si elle n’est pas spécifiée dans le cadrage.

### Réinitialisation
- Confirmation explicite.
- Archivage des six JSON sous `data/archives/AAAA-MM-JJ_HH-MM/`.
- Vérification de l’archive avant remplacement des fichiers actifs.
- Recréation des quatre JSON d’équipe à l’identique.
- Nouveau suivi initial et nouveau `messages.json` vide.
- `.env` intact ; nouvelle partie laissée en attente.

## 7. Méthodes métier envisagées

Signatures proposées à confirmer après inspection du code existant, de la version PHP IONOS et des schémas JSON. Elles ne constituent pas encore une autorisation de codage.

Classe proposée : `final class Supervision`.

| Méthode | Rôle |
|---|---|
| `lireFichierJson(string $chemin): array` | Lecture et décodage d’un fichier autorisé. |
| `validerStructureSuivi(array $donnees): void` | Contrôle de structure du suivi. |
| `validerConfigurationEquipe(array $donnees, int $numeroEquipe): void` | Contrôle de configuration d’équipe. |
| `modifierFichierJson(string $chemin, callable $modification): array` | Modification sous verrou. |
| `ecrireFichierJsonAtomiquement(string $chemin, array $donnees): void` | Écriture temporaire puis remplacement sûr. |
| `calculerTempsPartie(array $suivi, DateTimeImmutable $instantCourant): array` | Calcul des compteurs hors pauses. |
| `demarrerPartie(): array` | Démarrer une partie en attente. |
| `mettreEnPause(): array` | Mettre en pause. |
| `reprendrePartie(): array` | Reprendre. |
| `terminerPartie(): array` | Terminer définitivement. |
| `validerAnneeEquipe(int $numeroEquipe, string $anneeSaisie): array` | Validation côté serveur. |
| `envoyerMessage(string $contenu, array $destinataires): array` | Persister un message. |
| `listerMessagesPourEquipe(int $numeroEquipe): array` | Lister les messages d’une équipe. |
| `fermerMessagePourEquipe(string $identifiantMessage, int $numeroEquipe): array` | Fermer pour un destinataire précis. |
| `listerHistoriqueMessages(): array` | Consulter l’historique en supervision. |
| `reinitialiserPartie(): array` | Archiver puis initialiser une partie neuve. |

Les signatures définitives, le choix statique/instanciable, les exceptions et le schéma exact des messages seront validés avant leur implémentation.

## 8. Étapes de réalisation

Chaque sous-étape est isolée. Avant de coder, je présenterai les fichiers, signatures exactes, logique, impacts et méthode de validation, puis j’attendrai ton accord explicite.

### Étape 1 — Contrats et prérequis
1.1 Inventorier les six JSON, leurs types et champs ; distinguer année historique et `annee_attendue` ; proposer le schéma d’un message et faire valider ses propriétés. Aucun JSON n’est modifié.  
1.2 Vérifier version PHP IONOS, permissions d’écriture/archivage et emplacement privé de `data/` et `.env`.  
1.3 Valider les contrats des endpoints, statuts HTTP et champs visibles par administrateur, tableau de bord et équipe.

### Étape 2 — Service métier
2.1 Arrêter les signatures définitives de `Supervision`.  
2.2 Implémenter lecture et validation des JSON, avec gestion des erreurs et configurations incomplètes.  
2.3 Implémenter verrouillage et écriture atomique.  
2.4 Implémenter le calcul des compteurs et temps de résolution.  
2.5 Implémenter les transitions du cycle de vie.  
2.6 Implémenter la validation des années.  
2.7 Implémenter envoi, lecture, fermeture indépendante et historique des messages selon le schéma approuvé.  
2.8 Implémenter archivage et réinitialisation.

### Étape 3 — API
3.1 `public/api/supervision.php` : POST uniquement, session administrateur, CSRF, validation de commande, appel métier et réponse JSON maîtrisée. Commandes : démarrer, pause, reprise, arrêt confirmé, valider année, envoyer message, réinitialiser confirmé.  
3.2 `public/api/etat-partie.php` : GET uniquement, identité issue de la session et réponse filtrée par rôle. Aucun code ni année attendue ne doit être transmis.

### Étape 4 — Supervision
4.1 Intégrer le HTML/CSS du prototype en conservant les éléments visuels et les identifiants DOM nécessaires.  
4.2 Remplacer les mutations locales par les appels POST ; n’afficher un succès qu’après confirmation serveur ; gérer erreurs et doubles envois.  
4.3 Rafraîchir toutes les cinq secondes sans rechargement et sans écraser une saisie en cours.

### Étape 5 — Tableau de bord et Stargate
5.1 Synchroniser le tableau de bord en lecture seule toutes les cinq secondes.  
5.2 Intégrer la scène Stargate de référence sans réécrire ses animations.  
5.3 Connecter la soumission des cinq symboles ; identifier l’équipe depuis la session ; valider côté serveur et persister l’état de porte/tentatives.  
5.4 Connecter les notifications, le filtrage par équipe et leur fermeture individuelle.  
5.5 Appliquer pause et fin de partie côté serveur, tout en laissant les messages consultables et fermables.

## 9. Sécurité

- Contrôle des rôles par session sur chaque page et endpoint.
- CSRF sur toute écriture.
- Méthodes HTTP vérifiées.
- Chemins JSON définis côté serveur, jamais issus d’une entrée utilisateur.
- Échappement des sorties et messages rendus en texte brut.
- Codes et années comparés exclusivement côté serveur.
- Erreurs techniques sans chemins, secrets ou codes.
- Verrouillage des écritures et gestion des interruptions.
- Isolation stricte des données de chaque équipe.
- Pause et fin bloquent la progression même en cas de requête HTTP directe.

## 10. Validation et recette

Le cadrage exclut les tests unitaires. La validation reposera sur :
1. `php -l` sur chaque PHP créé/modifié, avec la version PHP confirmée.
2. Tests d’intégration des sessions, rôles, pages et endpoints.
3. Tests de sécurité : session absente, rôle incorrect, CSRF, équipe falsifiée, XSS, accès inter-équipes, fuite de données et entrées invalides.
4. Tests de concurrence et intégrité JSON.
5. Recette du chronométrage : attente, démarrage, pause, reprise, négatif, arrêt manuel et fin automatique.
6. Recette des codes : exact, bon ensemble mauvais ordre, incorrect, incomplet, répétition, indépendance et persistance.
7. Recette des années : incorrecte, correction, correcte, validation définitive et fin automatique.
8. Recette des messages : destinataire unique/multiple, fermeture indépendante, historique.
9. Recette de réinitialisation : archive des six JSON, configuration conservée, nouveau suivi, messages vides et `.env` intact.
10. Recette multi-écrans : supervision, tableau de bord et quatre équipes synchronisés sous cinq secondes.
11. Comparaison visuelle avec le prototype et le HTML Stargate source.

Un compte rendu sera fourni après chaque sous-étape. Aucun commit ne sera proposé si une erreur subsiste.

## 11. Points à confirmer au moment opportun

- Schéma exact d’un message dans `messages.json` : identifiant, contenu, horodatage, destinataires et état de fermeture individuel.
- Emplacement exact de la durée initiale dans le JSON.
- Valeurs configurées des codes, phrases et années attendues ; aucune valeur absente ne sera inventée.
- Version PHP IONOS et permissions réelles.
- Comportement de l’historique des notifications fermées côté équipe, si non défini plus précisément.
- Navigateurs et appareils utilisés le jour de l’événement.

## 12. Règles d’exécution

Le présent document est la référence de suivi : `IMPLEMENTATION_PLAN_SUPERVISION_PHP_JEUX_ASSEMBLEES_2026.md`. Il doit être validé avant le code. Une seule sous-étape sera exécutée à la fois. Toute classe, méthode ou fonction créée/modifiée sera documentée en français ; les textes applicatifs seront externalisés. Aucun comportement, champ JSON, dépendance ou valeur métier ne sera inventé. Toute dérogation aux instructions globales exige un accord préalable.
