# Plan d'implémentation - Migration de l'authentification de JSON vers MariaDB

## 1. Contexte & Référence

- **Ticket / Référence** : À compléter ; aucun identifiant de ticket n'est fourni dans les éléments confirmés.
- **Résumé du besoin et des modifications prévues** : Modifier exclusivement `ja_simplifier/public/login.php`, `ja_simplifier/src/Authentification.php` et `ja_simplifier/src/ConstantesAuthentification.php` afin que l'authentification centralisée et ses textes utilisent le stockage SQL MariaDB défini par le cadrage, et non des fichiers JSON ou une configuration d'identifiants stockée comme source applicative. `Authentification.php` est le pilote d'autorisation des joueurs : à partir de l'accès SQL validé, il détermine leurs droits d'accès au jeu et leur rattachement à une partie, une équipe et, lorsqu'il existe, un groupe. Une clé d'équipe autorise uniquement la porte de l'équipe correspondante ; la clé du tableau autorise uniquement `tableau-de-bord.php?equipe=0` ; les identifiants administrateur autorisent uniquement `supervision.php` ; la session contient une identité fiable ; la clé ne reste pas dans l'URL après authentification.
- **Sources utilisées et distinction entre instruction et spécification** : `ia/instructions_globales_projets.md` et `ja_simplifier/instructions/2_plan_implementation.md` sont des instructions de méthode de travail et de rédaction. `ja_simplifier/instructions/CADRAGE_JEUX_ASSEMBLEES_2026_v3.md` est la spécification fonctionnelle et technique. Le script `bdd/sql/ja2026_schema_avec_indices_et_reponses_json.sql` est un artefact SQL existant à vérifier ; il n'est pas remplacé par une hypothèse.
- **Règles SQL confirmées avant codage** : le script SQL fournit les tables `utilisateurs` et `cles_acces`, sans les colonnes `utilisateurs.actif`, `cles_acces.actif` ni `cles_acces.derniere_utilisation`. La partie n'a pas de règle de sélection spécifique à appliquer dans ce périmètre. La supervision est hors périmètre de codage de cette étape et utilise le rôle `ROLE_SUPERVISEUR`. La colonne `cles_acces.utilite` contient l'identifiant d'une page web. Les accès par clé sont en clair et ne sont acceptés que pour une identité `ROLE_PLAYER`, commune à tous les joueurs d'une partie ; la cible équipe reste portée par `equipe_id`. Le tableau de bord est rattaché à une partie uniquement. La cible `autre` n'est pas utilisée.

## 2. Synthèse de la solution technique

- Conserver `login.php` comme unique point d'entrée HTTP de l'authentification, de la normalisation de destination, de la validation CSRF et de la redirection.
- Faire évoluer `Authentification` afin qu'elle reçoive une connexion `PDO` issue du bootstrap existant, ou une abstraction explicitement confirmée par le responsable du projet. Elle produit une identité serveur contenant le rôle et les identifiants SQL de partie, d'équipe et de groupe disponibles pour l'accès autorisé. Le plan ne crée pas de seconde connexion et ne modifie pas `ja_simplifier/bootstrap.php`.
- Remplacer les lectures de secrets dans `.env` par des requêtes préparées vers le schéma SQL confirmé. Les paramètres doivent être liés typés ; aucune concaténation de valeur utilisateur ne doit apparaître dans une requête.
- Utiliser `password_verify()` pour le hash SQL du mot de passe utilisateur. Les clés d'accès lisibles doivent être comparées avec `hash_equals()` après vérification de l'identité `ROLE_PLAYER` et de la page web portée par `cles_acces.utilite`.
- Préserver les contrôles existants de destination, de session, de CSRF, de rôle, d'équipe et de redirection interne. Les données JSON restent autorisées uniquement dans les colonnes SQL explicitement prévues par le cadrage ; aucun fichier JSON de données applicatives ne doit être lu.
- Ne pas ajouter de bibliothèque. Le projet confirme PHP, PDO MySQL/MariaDB et les composants Composer Symfony existants ; aucune dépendance supplémentaire n'est nécessaire pour ce périmètre.

## 3. Fichiers et modules impactés

### Fichiers à modifier

- `ja_simplifier/public/login.php`
  - Rôle : point d'entrée GET/POST et rendu HTML des trois formulaires.
  - Méthodes/fonctions existantes impactées : aucune fonction nommée ; modifier le flux procédural d'initialisation, de chargement de connexion SQL, d'authentification et de redirection.
  - Nouvelles méthodes : aucune méthode PHP obligatoire ; toute extraction de fonction devra être explicitement validée avant codage.
- `ja_simplifier/src/Authentification.php`
  - Rôle : pilote d'autorisation SQL des joueurs, détermination de leurs rattachements partie/équipe/groupe, session, destinations, CSRF et redirection.
  - Méthodes existantes impactées : `chargerConfiguration`, `determinerIdentiteDepuisFormulaire`, `determinerIdentiteDepuisCleUrl`, ainsi que leurs contrats d'appel depuis `login.php`. Les méthodes `initialiserSessionSecurisee`, `normaliserDestination`, `destinationAutoriseePourIdentite`, `creerSession`, `genererJetonCsrf`, `verifierJetonCsrf`, `construireDestinationFinale` et `redirigerVers` doivent être réévaluées pour compatibilité mais ne doivent pas être modifiées hors besoin démontré.
  - Nouvelles méthodes : aucune signature ne doit être inventée avant validation du modèle SQL. Une méthode de lecture SQL pourra être créée uniquement si sa signature, ses paramètres PDO, son résultat normalisé et ses exceptions sont approuvés.
- `ja_simplifier/src/ConstantesAuthentification.php`
  - Rôle : textes affichés par la page de connexion.
  - Méthodes existantes impactées : aucune.
  - Nouvelles méthodes : aucune.
  - Constantes potentiellement impactées : uniquement les messages devenus inexacts après suppression du chargement `.env`; aucun texte ne doit être ajouté en ligne dans `login.php`.

### Fichiers consultés mais non modifiés dans ce périmètre

- `ja_simplifier/bootstrap.php` et `ja_simplifier/src/Database/Connexion.php` fournissent déjà une connexion PDO MariaDB configurée avec requêtes préparées. Leur contrat doit être vérifié lors de l'étape 1, mais leur modification est interdite par le périmètre utilisateur.
- `bdd/sql/ja2026_schema_avec_indices_et_reponses_json.sql` est la source de vérification du schéma disponible ; il n'est pas modifié par ce plan.

### Suppressions

- Aucun fichier n'est à supprimer.
- Aucun fichier JSON n'est à supprimer dans le cadre de cette modification des trois fichiers PHP.

## 4. Découpage en étapes séquentielles (avec Étapes, sous-étapes et cases à cocher)

- [x] **Étape 1 : Établir le contrat SQL réellement disponible avant toute modification**

  - **Objectif** : comparer le cadrage, le script SQL et le contrat PDO existant ; lever les ambiguïtés qui empêcheraient une implémentation fiable.
  - **Fichiers concernés** : `ja_simplifier/instructions/CADRAGE_JEUX_ASSEMBLEES_2026_v3.md`, `bdd/sql/ja2026_schema_avec_indices_et_reponses_json.sql`, `ja_simplifier/bootstrap.php`, `ja_simplifier/src/Database/Connexion.php`.

- [x] **Sous-étape 1.1 : Vérifier le point d'injection PDO**
    - **Description et rôle** : confirmer comment `login.php` peut obtenir l'objet `PDO` sans créer une connexion concurrente.
    - **Actions à mener** : relever la signature de `Connexion::creer`, le type retourné, les attributs PDO actifs et le chemin de chargement de `bootstrap.php`. Définir le flux exact permettant à `Authentification` d'exécuter ses requêtes avec cette connexion.
    - **Validation préalable** : vérifier que le flux retenu n'expose jamais les identifiants de connexion, ne lit pas une seconde source et reste compatible avec le chargement actuel.
    - **Bilan post-réalisation attendu** : contrat d'injection PDO documenté dans le plan d'exécution ; aucune modification de `bootstrap.php` ou `Connexion.php`.

- [x] **Sous-étape 1.2 : Confirmer le modèle SQL d'authentification**
    - **Description et rôle** : obtenir les colonnes et règles nécessaires pour administrateur, équipe, tableau de bord, partie active et clé d'accès.
    - **Actions à mener** : retenir `cles_acces.utilite` comme identifiant de page web, `cles_acces.cle_acces` comme clé lisible, `cles_acces.partie_id` comme rattachement de partie, `cles_acces.equipe_id` comme rattachement d'équipe et `cles_acces.groupe_id` comme rattachement de groupe lorsqu'il est renseigné. Vérifier que l'identité utilisateur possède `ROLE_PLAYER` avant d'accepter une clé ; un même `ROLE_PLAYER` est commun à tous les joueurs d'une partie. Produire une identité serveur portant le rôle et les identifiants SQL `partie_id`, `equipe_id` et `groupe_id` issus de l'accès validé. Ne pas utiliser la cible `autre`, ne pas ajouter de filtre sur des colonnes `actif` et ne pas prévoir de mise à jour de `derniere_utilisation`, cette colonne n'étant pas utilisée dans le contrat retenu.
    - **Validation préalable** : faire valider par le responsable le tableau `entrée -> requête -> résultat -> identité de session` avant d'écrire une requête.
    - **Bilan post-réalisation attendu** : contrat SQL exhaustif, sans colonne ni valeur inventée ; les règles d'identité `ROLE_PLAYER`, de page web, de partie, d'équipe et de groupe sont établies.

- [ ] **Étape 2 : Adapter le contrat interne de `Authentification` au stockage SQL validé**

  - **Objectif** : remplacer uniquement les sources d'identifiants confirmées comme obsolètes, tout en conservant les règles de session, de sécurité et de routage.
  - **Fichiers concernés** : `ja_simplifier/src/Authentification.php`.

  - [x] **Sous-étape 2.1 : Revoir `chargerConfiguration`**
    - **Description et rôle** : supprimer son rôle de chargement des secrets `.env` si le contrat SQL validé rend cette lecture obsolète.
    - **Actions à mener** : ne conserver que les paramètres réellement nécessaires au fonctionnement non secret, ou remplacer la méthode par une signature PDO explicitement approuvée. Ne jamais charger un mot de passe ou une clé SQL sous forme de constante applicative si la base en est la source de vérité.
    - **Validation préalable** : comparer chaque appel existant dans `login.php` avec le nouveau contrat et vérifier qu'aucun appel ne reçoit encore un tableau de secrets `.env`.
    - **Bilan post-réalisation attendu** : suppression du couplage entre l'authentification et les variables `IDENTIFIANT_SUPERVISION`, `MOT_DE_PASSE_SUPERVISION`, `CLE_TABLEAU_DE_BORD` et `CLE_EQUIPE_1` à `CLE_EQUIPE_4`, uniquement si le contrat SQL les remplace effectivement.

  - [ ] **Sous-étape 2.2 : Revoir `determinerIdentiteDepuisFormulaire`**
    - **Description et rôle** : transformer les champs POST en identité SQL validée.
    - **Actions à mener** : conserver la distinction entre formulaire équipe (`identifiant` et `cle`), tableau (`cle`) et administrateur (`identifiant` et `mot_de_passe`). Valider les types et valeurs avant requête, sélectionner uniquement les lignes correspondant aux relations et règles SQL approuvées, vérifier les hashes ou empreintes selon le contrat approuvé, et retourner une identité serveur contenant le rôle, `partie_id`, `equipe_id` et `groupe_id` lorsque ces rattachements existent dans la ligne d'accès SQL. Pour l'accès joueur, vérifier obligatoirement `ROLE_PLAYER` avant de retourner l'identité. Retourner `null` pour toute combinaison de champs inconnue, expirée, absente ou incompatible. Aucun filtre sur une colonne `actif` ne doit être ajouté.
    - **Validation préalable** : faire relire les requêtes préparées et leur mapping de résultat ; vérifier qu'aucune donnée sensible n'est écrite dans les logs.
    - **Bilan post-réalisation attendu** : les identités ne proviennent plus d'un tableau de secrets local ; elles proviennent exclusivement du résultat SQL et de la vérification cryptographique validée.

  - [ ] **Sous-étape 2.3 : Revoir `determinerIdentiteDepuisCleUrl`**
    - **Description et rôle** : authentifier une clé présente dans l'URL sans autoriser de changement de cible.
    - **Actions à mener** : utiliser la destination normalisée pour imposer la correspondance entre l'identifiant de page contenu dans `cles_acces.utilite`, `equipe=1` à `4` ou `equipe=0`, la cible SQL et l'identité `ROLE_PLAYER` produite. Refuser une clé absente, inconnue, rattachée à une autre page, à une autre partie ou à une autre équipe. Ne pas mettre à jour de date d'utilisation.
    - **Validation préalable** : valider les cas acceptés et refusés du cadrage, notamment une clé d'équipe sur le tableau de bord et une clé du tableau sur une porte.
    - **Bilan post-réalisation attendu** : l'URL ne sert qu'à initier une authentification contrôlée ; elle ne détermine jamais seule le rôle ou l'équipe.

  - [ ] **Sous-étape 2.4 : Préserver les méthodes de sécurité non liées au stockage**
    - **Description et rôle** : éviter une régression sur destination, CSRF, session et redirection.
    - **Actions à mener** : conserver les contrats de `normaliserDestination`, `destinationAutoriseePourIdentite`, `creerSession`, `genererJetonCsrf`, `verifierJetonCsrf`, `construireDestinationFinale` et `redirigerVers`. Modifier une méthode uniquement si le nouveau contrat SQL impose un changement de type ; conserver `session_regenerate_id(true)`, le cookie `HttpOnly`, `SameSite=Lax`, la suppression de `cle` et le code HTTP 303.
    - **Validation préalable** : comparer les signatures et les structures de retour avant/après ; vérifier que le HTML n'est pas mélangé à la logique SQL.
    - **Bilan post-réalisation attendu** : le changement de stockage n'élargit ni les destinations ni les droits de session.

- [ ] **Étape 3 : Adapter le flux HTTP de `login.php`**

  - **Objectif** : injecter la connexion PDO validée et appeler les nouveaux contrats sans modifier le rendu visuel requis.
  - **Fichiers concernés** : `ja_simplifier/public/login.php`, avec consultation de `ja_simplifier/bootstrap.php`.

  - [ ] **Sous-étape 3.1 : Initialiser les dépendances SQL**
    - **Description et rôle** : rendre la connexion MariaDB disponible avant le traitement GET/POST.
    - **Actions à mener** : charger le bootstrap existant selon son contrat réel, capturer les exceptions de configuration ou de base sans afficher leur détail, et conserver le message public `MESSAGE_CONFIGURATION_INDISPONIBLE`. Ne pas afficher DSN, hôte, requête, identifiant ou secret.
    - **Validation préalable** : vérifier que les exceptions sont journalisées sans secrets et que l'absence de connexion empêche toute authentification.
    - **Bilan post-réalisation attendu** : `login.php` n'appelle plus `chargerConfiguration` pour obtenir les identifiants si le contrat SQL est validé.

  - [ ] **Sous-étape 3.2 : Adapter le traitement GET avec clé**
    - **Description et rôle** : traiter une clé URL par SQL puis rediriger vers une destination interne sans clé.
    - **Actions à mener** : conserver la normalisation de `destination`, l'extraction contrôlée de `cle`, l'appel à `determinerIdentiteDepuisCleUrl`, le contrôle `destinationAutoriseePourIdentite`, `creerSession`, `construireDestinationFinale` et `redirigerVers`. Conserver le comportement d'affichage en cas d'échec.
    - **Validation préalable** : relire les scénarios du cadrage 15.1 et vérifier l'absence de redirection externe.
    - **Bilan post-réalisation attendu** : le flux GET utilise SQL sans divulguer la clé dans la destination finale.

  - [ ] **Sous-étape 3.3 : Adapter le traitement POST**
    - **Description et rôle** : traiter les trois formulaires avec CSRF et SQL.
    - **Actions à mener** : conserver l'ordre de garde : session disponible, CSRF valide, dépendance SQL disponible, destination valide, puis validation de l'identité. Transmettre la connexion et uniquement les données nécessaires au contrat SQL. Refuser les mélanges de champs et les identités incompatibles avec la destination. Rediriger seulement après création de session.
    - **Validation préalable** : vérifier chaque branche de sortie et le maintien des messages centralisés.
    - **Bilan post-réalisation attendu** : aucune authentification POST ne lit `.env` ou un JSON ; les formulaires HTML restent fonctionnels.

- [ ] **Étape 4 : Réviser les constantes de présentation et les documentations PHP**

  - **Objectif** : garantir que les messages décrivent le fonctionnement SQL et que toute classe ou méthode modifiée reste documentée en français.
  - **Fichiers concernés** : `ja_simplifier/src/ConstantesAuthentification.php`, `ja_simplifier/src/Authentification.php`, `ja_simplifier/public/login.php`.

  - [ ] **Sous-étape 4.1 : Réviser les constantes nécessaires**
    - **Description et rôle** : conserver un vocabulaire public cohérent avec les erreurs SQL génériques.
    - **Actions à mener** : modifier ou ajouter uniquement les constantes nécessaires pour distinguer erreur d'authentification, destination invalide, CSRF invalide et indisponibilité du service. Ne jamais exposer le nom d'une table, une requête, un identifiant SQL ou un détail d'exception.
    - **Validation préalable** : vérifier chaque constante utilisée par `login.php` et l'absence de texte applicatif ajouté en ligne.
    - **Bilan post-réalisation attendu** : textes centralisés, en français, sans fuite d'information.

  - [ ] **Sous-étape 4.2 : Vérifier les PHPDoc**
    - **Description et rôle** : documenter les contrats modifiés pour permettre une exécution par une autre IA sans interprétation implicite.
    - **Actions à mener** : mettre à jour les PHPDoc de `Authentification` et de toute méthode modifiée avec paramètres, types de tableaux structurés, valeurs de retour et exceptions en français. Ne pas documenter formellement les variables ou constantes, conformément aux instructions globales.
    - **Validation préalable** : comparer chaque signature documentée avec la signature réellement implémentée.
    - **Bilan post-réalisation attendu** : documentation PHP complète et cohérente ; aucune documentation anglaise ajoutée.

- [ ] **Étape 5 : Validation finale sans création de tests automatisés**

  - **Objectif** : vérifier statiquement et manuellement le résultat en respectant la stratégie demandée : pas de tests automatisés à créer.
  - **Fichiers concernés** : les trois fichiers PHP modifiés et les contrats SQL/PDO consultés.

  - [ ] **Sous-étape 5.1 : Contrôles syntaxiques et de dépendances**
    - **Description et rôle** : détecter les erreurs PHP immédiates.
    - **Actions à mener** : exécuter `php -l` sur `ja_simplifier/public/login.php`, `ja_simplifier/src/Authentification.php` et `ja_simplifier/src/ConstantesAuthentification.php`. Vérifier les chemins `require_once`, les imports, les types PDO et les signatures d'appel.
    - **Validation préalable** : confirmer que la commande `php` disponible correspond au runtime déclaré par l'environnement ; ne pas installer Python, Node ou une dépendance supplémentaire.
    - **Bilan post-réalisation attendu** : trois fichiers syntaxiquement valides et chargements résolus.

  - [ ] **Sous-étape 5.2 : Revue statique de sécurité et de périmètre**
    - **Description et rôle** : vérifier l'absence de régression et d'extrapolation.
    - **Actions à mener** : rechercher toute lecture de fichiers JSON, toute lecture des anciennes variables de secret, toute concaténation de valeur utilisateur dans SQL, toute redirection utilisant une valeur brute, tout log contenant une clé ou un mot de passe, et toute modification hors des trois fichiers autorisés.
    - **Validation préalable** : comparer le diff Git à la liste exhaustive de la section 3.
    - **Bilan post-réalisation attendu** : aucun accès JSON d'authentification, aucune injection SQL, aucune fuite de secret et aucun fichier hors périmètre modifié.

  - **Documentation du code requise** : toute classe, méthode ou fonction créée ou modifiée doit disposer d'une PHPDoc complète en français. Les commentaires expliquant les protections contre les avertissements, les secrets ou le flux SQL doivent également être en français. Aucune documentation formelle n'est requise pour les variables et constantes.
  - **Critères d'acceptation / Validation** : le contrat SQL est confirmé ; les trois fichiers utilisent PDO et les requêtes préparées validées ; les scénarios du cadrage 15.1 sont couverts par revue manuelle ; `php -l` réussit sur les trois fichiers ; aucun JSON applicatif ni secret `.env` n'est utilisé comme source d'authentification ; la clé est absente de l'URL après authentification ; les erreurs publiques restent génériques.

## 5. Stratégie de tests

- pas de tests automatisés, conformément à la demande.
- Les validations autorisées dans ce plan sont des contrôles syntaxiques, une revue statique du diff, une revue des requêtes préparées et une vérification manuelle des scénarios d'acceptation du cadrage. Ces contrôles ne doivent pas être présentés comme une couverture de tests automatisés.
- Toute vérification nécessitant une base MariaDB réelle doit utiliser un environnement de développement et des données non sensibles ; aucune clé réelle, aucun mot de passe réel et aucune donnée de production ne doivent être inscrits dans le dépôt ou les logs.

## 6. Précautions et points de vigilance

- Ne pas implémenter une requête avant confirmation de `cles_acces`, de la partie active et du rôle SQL ; ces éléments sont actuellement contradictoires ou absents du script inspecté.
- Ne pas transformer les colonnes `JSON` de `equipes.parametres`, `groupes.parametres` ou `journal.donnees` en fichiers JSON ; le cadrage réserve ces colonnes aux paramètres souples et interdit les anciens fichiers de données actifs.
- Toutes les requêtes doivent être préparées avec paramètres liés ; aucune valeur issue de `$_GET`, `$_POST` ou d'une session reçue ne doit être interpolée dans SQL.
- Les secrets ne doivent jamais être enregistrés dans les logs, les messages HTML, les URLs finales ou les exceptions affichées.
- La session doit être régénérée après authentification et conserver uniquement l'identité normalisée ; elle ne doit pas conserver la clé saisie.
- Le contrôle de destination doit rester indépendant de la valeur brute de `equipe` après normalisation ; un utilisateur ne doit pas pouvoir modifier l'équipe par l'URL après authentification.
- Les opérations SQL qui sélectionnent une clé puis mettent à jour `derniere_utilisation` doivent respecter le contrat transactionnel confirmé ; ne pas simuler cette transaction par deux requêtes non coordonnées.
- Les changements visuels de `login.php` sont hors périmètre ; seules les dépendances et le flux serveur nécessaires à SQL peuvent être modifiés.
- Aucun message de commit ne doit être proposé tant que les contrôles syntaxiques et la revue de sécurité de l'étape 5 ne sont pas réussis.
