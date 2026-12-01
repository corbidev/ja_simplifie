-- ============================================================
-- JEUX ASSEMBLÉES 2026
-- Structure complète de la base de données
-- Compatible MariaDB 11.8
--
-- 8 tables de référence
-- 9 tables métier
-- Total : 17 tables
--
-- Principales règles intégrées :
-- - Une équipe possède un numéro unique dans sa partie.
-- - Un groupe possède un numéro unique dans son équipe.
-- - Une clé d'accès est unique dans toute l'application.
-- - Un identifiant utilisateur est unique dans toute l'application.
-- - La réponse finale saisie est un texte libre.
-- - L'état de lecture d'une notification est géré par destinataire.
-- ============================================================

SET NAMES utf8mb4;

-- ============================================================
-- 1. TABLES DE RÉFÉRENCE
-- Identifiants numériques AUTO_INCREMENT
-- ============================================================

CREATE TABLE IF NOT EXISTS etats_partie (
    id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code VARCHAR(30) NOT NULL,
    libelle VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_etats_partie_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS etats_porte (
    id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code VARCHAR(30) NOT NULL,
    libelle VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_etats_porte_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS etats_resolution (
    id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code VARCHAR(30) NOT NULL,
    libelle VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_etats_resolution_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS types_destinataires (
    id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code VARCHAR(30) NOT NULL,
    libelle VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_types_destinataires_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS types_evenements (
    id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code VARCHAR(60) NOT NULL,
    libelle VARCHAR(150) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_types_evenements_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS niveaux_journal (
    id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code VARCHAR(30) NOT NULL,
    libelle VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_niveaux_journal_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS roles_utilisateur (
    id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code VARCHAR(30) NOT NULL,
    libelle VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_roles_utilisateur_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS pages_acces (
    id TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code VARCHAR(50) NOT NULL,
    libelle VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_pages_acces_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 2. DONNÉES INITIALES DES TABLES DE RÉFÉRENCE
-- INSERT IGNORE permet de relancer le script sans dupliquer
-- les codes déjà présents.
-- ============================================================

INSERT IGNORE INTO etats_partie (id, code, libelle) VALUES
(1, 'en_attente', 'En attente'),
(2, 'en_cours', 'En cours'),
(3, 'en_pause', 'En pause'),
(4, 'terminee', 'Terminée');

INSERT IGNORE INTO etats_porte (id, code, libelle) VALUES
(1, 'fermee', 'Fermée'),
(2, 'ouverte', 'Ouverte'),
(3, 'explosee', 'Explosée'),
(4, 'reinitialisee', 'Réinitialisée');

INSERT IGNORE INTO etats_resolution (id, code, libelle) VALUES
(1, 'non_resolue', 'Non résolue'),
(2, 'resolue', 'Résolue');

INSERT IGNORE INTO types_destinataires (id, code, libelle) VALUES
(1, 'tous', 'Tous'),
(2, 'equipe', 'Équipe'),
(3, 'groupe', 'Groupe');

INSERT IGNORE INTO types_evenements (id, code, libelle) VALUES
(1, 'partie_creee', 'Partie créée'),
(2, 'partie_demarree', 'Partie démarrée'),
(3, 'partie_mise_en_pause', 'Partie mise en pause'),
(4, 'partie_reprise', 'Partie reprise'),
(5, 'partie_cloturee', 'Partie clôturée'),
(6, 'porte_tentative_code_incorrect', 'Tentative de code incorrect'),
(7, 'porte_ouverte', 'Porte ouverte'),
(8, 'porte_explosee', 'Porte explosée'),
(9, 'porte_reinitialisee', 'Porte réinitialisée'),
(10, 'annee_saisie_incorrecte', 'Réponse finale incorrecte'),
(11, 'annee_validee', 'Réponse finale validée'),
(12, 'notification_creee', 'Notification créée'),
(13, 'notification_lue', 'Notification lue'),
(14, 'erreur_technique', 'Erreur technique'),
(15, 'exception_php', 'Exception PHP'),
(16, 'erreur_base_donnees', 'Erreur base de données'),
(17, 'erreur_requete_sql', 'Erreur requête SQL'),
(18, 'erreur_validation_donnees', 'Erreur validation données'),
(19, 'erreur_configuration', 'Erreur configuration'),
(20, 'erreur_acces', 'Erreur accès'),
(21, 'acces_refuse', 'Accès refusé'),
(22, 'ressource_introuvable', 'Ressource introuvable'),
(23, 'operation_interrompue', 'Opération interrompue'),
(24, 'test', 'Test');

INSERT IGNORE INTO niveaux_journal (id, code, libelle) VALUES
(1, 'information', 'Information'),
(2, 'avertissement', 'Avertissement'),
(3, 'erreur', 'Erreur');

INSERT IGNORE INTO roles_utilisateur (id, code, libelle) VALUES
(1, 'ROLE_USER', 'Utilisateur authentifié'),
(2, 'ROLE_PLAYER', 'Joueur'),
(3, 'ROLE_SUPERVISEUR', 'Superviseur'),
(4, 'ROLE_ADMIN', 'Administrateur'),
(5, 'ROLE_SUPER_ADMIN', 'Webmaster');

INSERT IGNORE INTO pages_acces (id, code, libelle) VALUES
(1, 'porte', 'Porte des étoiles');

-- ============================================================
-- 3. TABLE PARTIES
-- ============================================================

CREATE TABLE IF NOT EXISTS parties (
    id CHAR(36) NOT NULL,
    etat_id TINYINT UNSIGNED NOT NULL,

    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    date_demarrage DATETIME NULL,
    date_pause DATETIME NULL,
    date_fin DATETIME NULL,
    date_cloture DATETIME NULL,

    -- Durée initiale du compte à rebours, en secondes.
    duree_total_compte_a_rebours_secondes INT UNSIGNED NULL,
    temps_pause_cumule_secondes INT UNSIGNED NOT NULL DEFAULT 0,

    PRIMARY KEY (id),
    KEY idx_parties_etat (etat_id),

    CONSTRAINT fk_parties_etats
        FOREIGN KEY (etat_id)
        REFERENCES etats_partie (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 4. TABLE EQUIPES
-- Le numéro d'équipe est unique au sein d'une partie.
-- ============================================================

CREATE TABLE IF NOT EXISTS equipes (
    id CHAR(36) NOT NULL,
    partie_id CHAR(36) NOT NULL,

    numero_equipe TINYINT UNSIGNED NOT NULL,

    phrase_cle TEXT NULL,
    code_porte VARCHAR(100) NULL,
    code_final VARCHAR(100) NULL,

    -- Paramètres souples propres à l'équipe.
    -- Il s'agit d'une colonne JSON MariaDB, pas d'un fichier JSON.
    parametres JSON NOT NULL,

    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    -- Clé technique nécessaire aux clés étrangères composites.
    UNIQUE KEY uk_equipes_partie_id (partie_id, id),

    -- Règle métier : pas deux fois le même numéro dans une partie.
    UNIQUE KEY uk_equipes_numero_par_partie (partie_id, numero_equipe),

    KEY idx_equipes_partie (partie_id),

    CONSTRAINT fk_equipes_parties
        FOREIGN KEY (partie_id)
        REFERENCES parties (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 5. TABLE GROUPES
-- Le numéro de groupe est unique au sein d'une équipe.
-- ============================================================

CREATE TABLE IF NOT EXISTS groupes (
    id CHAR(36) NOT NULL,
    equipe_id CHAR(36) NOT NULL,

    numero_groupe TINYINT UNSIGNED NOT NULL,
    nom VARCHAR(100) NOT NULL,

    -- Paramètres souples propres au groupe.
    parametres JSON NOT NULL,

    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    -- Clé technique nécessaire aux clés étrangères composites.
    UNIQUE KEY uk_groupes_equipe_id (equipe_id, id),

    -- Règle métier : pas deux fois le même numéro dans une équipe.
    UNIQUE KEY uk_groupes_numero_par_equipe (equipe_id, numero_groupe),

    KEY idx_groupes_equipe (equipe_id),

    CONSTRAINT fk_groupes_equipes
        FOREIGN KEY (equipe_id)
        REFERENCES equipes (id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 6. TABLE PARTIE_EQUIPES
-- Suivi de la progression de chaque équipe dans une partie.
-- La réponse finale saisie est un texte libre.
-- ============================================================

CREATE TABLE IF NOT EXISTS partie_equipes (
    partie_id CHAR(36) NOT NULL,
    equipe_id CHAR(36) NOT NULL,

    nombre_tentatives_porte INT UNSIGNED NOT NULL DEFAULT 0,

    etat_porte_id TINYINT UNSIGNED NOT NULL,
    porte_ouverte BOOLEAN NOT NULL DEFAULT FALSE,

    etat_resolution_annee_id TINYINT UNSIGNED NOT NULL,
    reponse_saisie VARCHAR(100) NULL,

    instant_validation_correcte DATETIME NULL,
    temps_resolution_secondes INT UNSIGNED NULL,

    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (partie_id, equipe_id),

    KEY idx_partie_equipes_equipe (equipe_id),
    KEY idx_partie_equipes_etat_porte (etat_porte_id),
    KEY idx_partie_equipes_etat_resolution (etat_resolution_annee_id),

    CONSTRAINT fk_partie_equipes_equipes
        FOREIGN KEY (partie_id, equipe_id)
        REFERENCES equipes (partie_id, id)
        ON DELETE CASCADE,

    CONSTRAINT fk_partie_equipes_etats_porte
        FOREIGN KEY (etat_porte_id)
        REFERENCES etats_porte (id),

    CONSTRAINT fk_partie_equipes_etats_resolution
        FOREIGN KEY (etat_resolution_annee_id)
        REFERENCES etats_resolution (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 7. TABLE NOTIFICATIONS
-- Une notification contient le message commun.
-- Ses destinataires et leur état de lecture sont dans
-- notification_destinataires : une ligne par destinataire.
-- ============================================================

CREATE TABLE IF NOT EXISTS notifications (
    id CHAR(36) NOT NULL,
    partie_id CHAR(36) NOT NULL,

    type_destinataire_id TINYINT UNSIGNED NOT NULL,
    type_notification VARCHAR(50) NOT NULL,
    contenu TEXT NOT NULL,

    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    -- Clé composite utilisée pour garantir que chaque destinataire
    -- appartient à la même partie que la notification.
    UNIQUE KEY uk_notifications_partie_id (partie_id, id),

    KEY idx_notifications_partie (partie_id),
    KEY idx_notifications_type_destinataire (type_destinataire_id),

    CONSTRAINT fk_notifications_parties
        FOREIGN KEY (partie_id)
        REFERENCES parties (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_notifications_types_destinataires
        FOREIGN KEY (type_destinataire_id)
        REFERENCES types_destinataires (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 8. TABLE NOTIFICATION_DESTINATAIRES
-- Une ligne représente la réception d'une notification par
-- une équipe ou, si nécessaire, un groupe.
-- La lecture/fermeture est indépendante pour chaque ligne.
-- Les lignes sont conservées pour l'historique.
-- ============================================================

CREATE TABLE IF NOT EXISTS notification_destinataires (
    id CHAR(36) NOT NULL,
    notification_id CHAR(36) NOT NULL,

    partie_id CHAR(36) NOT NULL,
    equipe_id CHAR(36) NOT NULL,
    groupe_id CHAR(36) NULL,

    lu BOOLEAN NOT NULL DEFAULT FALSE,
    date_lecture DATETIME NULL,

    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    KEY idx_notification_destinataires_notification (notification_id),
    KEY idx_notification_destinataires_equipe (partie_id, equipe_id),
    KEY idx_notification_destinataires_groupe (equipe_id, groupe_id),
    KEY idx_notification_destinataires_etat_lecture (equipe_id, lu),

    CONSTRAINT fk_notification_destinataires_notifications
        FOREIGN KEY (partie_id, notification_id)
        REFERENCES notifications (partie_id, id)
        ON DELETE CASCADE,

    CONSTRAINT fk_notification_destinataires_partie_equipe
        FOREIGN KEY (partie_id, equipe_id)
        REFERENCES partie_equipes (partie_id, equipe_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_notification_destinataires_groupes
        FOREIGN KEY (equipe_id, groupe_id)
        REFERENCES groupes (equipe_id, id)
        ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 9. TABLE JOURNAL
-- ============================================================

CREATE TABLE IF NOT EXISTS journal (
    id CHAR(36) NOT NULL,

    partie_id CHAR(36) NULL,
    equipe_id CHAR(36) NULL,
    groupe_id CHAR(36) NULL,

    type_evenement_id TINYINT UNSIGNED NOT NULL,
    niveau_id TINYINT UNSIGNED NOT NULL,

    origine VARCHAR(100) NULL,
    acteur VARCHAR(100) NULL,
    libelle VARCHAR(255) NOT NULL,
    description TEXT NULL,
    donnees JSON NULL,

    date_evenement DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    KEY idx_journal_partie (partie_id),
    KEY idx_journal_equipe (partie_id, equipe_id),
    KEY idx_journal_groupe (equipe_id, groupe_id),
    KEY idx_journal_date (date_evenement),
    KEY idx_journal_type_evenement (type_evenement_id),
    KEY idx_journal_niveau (niveau_id),

    CONSTRAINT fk_journal_partie_equipes
        FOREIGN KEY (partie_id, equipe_id)
        REFERENCES partie_equipes (partie_id, equipe_id),

    CONSTRAINT fk_journal_groupes
        FOREIGN KEY (equipe_id, groupe_id)
        REFERENCES groupes (equipe_id, id),

    CONSTRAINT fk_journal_types_evenements
        FOREIGN KEY (type_evenement_id)
        REFERENCES types_evenements (id),

    CONSTRAINT fk_journal_niveaux
        FOREIGN KEY (niveau_id)
        REFERENCES niveaux_journal (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 10. TABLE UTILISATEURS
-- L'identifiant est unique dans toute l'application.
-- Les comptes joueurs communs peuvent avoir partie_id = NULL.
-- ============================================================

CREATE TABLE IF NOT EXISTS utilisateurs (
    id CHAR(36) NOT NULL,
    partie_id CHAR(36) NULL,

    role_id TINYINT UNSIGNED NOT NULL,

    identifiant VARCHAR(100) NOT NULL,
    mot_de_passe_hash VARCHAR(255) NULL,
    code_secret_hash VARCHAR(255) NULL,

    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    derniere_connexion DATETIME NULL,

    PRIMARY KEY (id),

    -- Règle métier : un identifiant ne peut exister qu'une fois,
    -- quelle que soit la partie ou le rôle.
    UNIQUE KEY uk_utilisateurs_identifiant (identifiant),

    KEY idx_utilisateurs_partie (partie_id),
    KEY idx_utilisateurs_role (role_id),

    CONSTRAINT fk_utilisateurs_parties
        FOREIGN KEY (partie_id)
        REFERENCES parties (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_utilisateurs_roles
        FOREIGN KEY (role_id)
        REFERENCES roles_utilisateur (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- 11. TABLE CLES_ACCES
-- Une clé est associée à une seule page et à une cible
-- (partie/équipe/groupe).
-- Une clé ne peut être réutilisée dans aucune autre partie.
-- Les clés sont conservées en clair conformément à la décision
-- de cadrage ; elles ne sont utilisables qu'après authentification.
-- ============================================================

CREATE TABLE IF NOT EXISTS cles_acces (
    id CHAR(36) NOT NULL,

    partie_id CHAR(36) NOT NULL,
    equipe_id CHAR(36) NULL,
    groupe_id CHAR(36) NULL,

    pages_acces_id TINYINT UNSIGNED NOT NULL,

    cle_acces VARCHAR(128) NOT NULL,

    date_creation DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_modification DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),

    -- Règle métier : unicité globale, toutes parties confondues.
    UNIQUE KEY uk_cles_acces_cle_globale (cle_acces),

    KEY idx_cles_acces_partie (partie_id),
    KEY idx_cles_acces_equipe (partie_id, equipe_id),
    KEY idx_cles_acces_groupe (equipe_id, groupe_id),
    KEY idx_cles_acces_page (pages_acces_id),

    CONSTRAINT fk_cles_acces_parties
        FOREIGN KEY (partie_id)
        REFERENCES parties (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_cles_acces_equipes
        FOREIGN KEY (partie_id, equipe_id)
        REFERENCES equipes (partie_id, id)
        ON DELETE CASCADE,

    CONSTRAINT fk_cles_acces_groupes
        FOREIGN KEY (equipe_id, groupe_id)
        REFERENCES groupes (equipe_id, id)
        ON DELETE CASCADE,

    CONSTRAINT fk_cles_acces_pages
        FOREIGN KEY (pages_acces_id)
        REFERENCES pages_acces (id),

    CONSTRAINT chk_cles_acces_groupe_avec_equipe
        CHECK (groupe_id IS NULL OR equipe_id IS NOT NULL)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- FIN DU SCRIPT
-- ============================================================
