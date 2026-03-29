-- =============================================================================
-- Arena 7x7 - Schema Completo Unificado
-- =============================================================================
-- Versão: 3.0
-- Data: 2026-01-16
-- Descrição: Todas as tabelas necessárias para o sistema Arena 7x7
--            Compatível com: C++ (arena7x7.cpp) + PHP (site)
-- =============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- =============================================================================
-- REMOVER TABELAS EXISTENTES (ordem correta para evitar erros de FK)
-- =============================================================================

DROP TABLE IF EXISTS `arena7x7_item_summary`;
DROP TABLE IF EXISTS `arena7x7_damage_by_target`;
DROP TABLE IF EXISTS `arena7x7_skill_summary`;
DROP TABLE IF EXISTS `arena7x7_attack_log`;
DROP TABLE IF EXISTS `arena7x7_item_log`;
DROP TABLE IF EXISTS `arena7x7_skill_log`;
DROP TABLE IF EXISTS `arena7x7_heal_log`;
DROP TABLE IF EXISTS `arena7x7_kill_log`;
DROP TABLE IF EXISTS `arena7x7_kills`;
DROP TABLE IF EXISTS `arena7x7_items_used`;
DROP TABLE IF EXISTS `arena7x7_item_usage`;
DROP TABLE IF EXISTS `arena7x7_support_by_target`;
DROP TABLE IF EXISTS `arena7x7_support_log`;
DROP TABLE IF EXISTS `arena7x7_damage_by_skill`;
DROP TABLE IF EXISTS `arena7x7_damage_log`;
DROP TABLE IF EXISTS `arena7x7_match_stats`;
DROP TABLE IF EXISTS `arena7x7_match_players`;
DROP TABLE IF EXISTS `arena7x7_matches`;
DROP TABLE IF EXISTS `arena7x7_ranking_by_class`;
DROP TABLE IF EXISTS `arena7x7_ranking`;
DROP TABLE IF EXISTS `arena7x7_guild_ranking`;
DROP TABLE IF EXISTS `arena7x7_seasons`;
DROP TABLE IF EXISTS `arena7x7_site_users`;
DROP TABLE IF EXISTS `arena7x7_site_config`;

-- =============================================================================
-- TABELA 1: arena7x7_seasons
-- Controle de temporadas
-- USADO POR: PHP
-- =============================================================================

CREATE TABLE `arena7x7_seasons` (
    `season_id` SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `season_name` VARCHAR(50) NOT NULL DEFAULT '',
    `start_date` DATETIME NOT NULL,
    `end_date` DATETIME DEFAULT NULL,
    `status` ENUM('active', 'inactive', 'finished') NOT NULL DEFAULT 'inactive',
    `is_active` TINYINT(1) NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`season_id`),
    INDEX `idx_active` (`is_active`),
    INDEX `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Inserir season padrão
INSERT INTO `arena7x7_seasons` (`season_id`, `season_name`, `start_date`, `status`, `is_active`) 
VALUES (1, 'Season 1', NOW(), 'active', 1);

-- =============================================================================
-- TABELA 2: arena7x7_ranking
-- Ranking geral de jogadores (estatísticas acumuladas)
-- USADO POR: C++, PHP
-- =============================================================================

CREATE TABLE `arena7x7_ranking` (
    `char_id` INT UNSIGNED NOT NULL,
    `char_name` VARCHAR(30) NOT NULL DEFAULT '',
    `account_id` INT UNSIGNED NOT NULL DEFAULT 0,
    `guild_id` INT UNSIGNED NOT NULL DEFAULT 0,
    `guild_name` VARCHAR(24) NOT NULL DEFAULT '',
    `job_class` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `wins` INT UNSIGNED NOT NULL DEFAULT 0,
    `losses` INT UNSIGNED NOT NULL DEFAULT 0,
    `ties` INT UNSIGNED NOT NULL DEFAULT 0,
    `matches_played` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_kills` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_deaths` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_assists` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_damage_done` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `total_damage_received` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `total_healing_done` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `total_skills_used` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_items_used` INT UNSIGNED NOT NULL DEFAULT 0,
    `points` INT NOT NULL DEFAULT 1000,
    `season_points` INT NOT NULL DEFAULT 0,
    `best_damage_match` INT UNSIGNED NOT NULL DEFAULT 0,
    `best_killstreak` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `best_kills_match` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `best_streak` INT UNSIGNED NOT NULL DEFAULT 0,
    `top_damage` INT UNSIGNED NOT NULL DEFAULT 0,
    `last_match` DATETIME DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`char_id`),
    INDEX `idx_char_name` (`char_name`),
    INDEX `idx_account_id` (`account_id`),
    INDEX `idx_guild_id` (`guild_id`),
    INDEX `idx_points` (`points` DESC),
    INDEX `idx_season_points` (`season_points` DESC),
    INDEX `idx_wins` (`wins` DESC),
    INDEX `idx_matches` (`matches_played` DESC),
    INDEX `idx_kills` (`total_kills` DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 3: arena7x7_ranking_by_class
-- Ranking por classe específica
-- USADO POR: C++, PHP
-- =============================================================================

CREATE TABLE `arena7x7_ranking_by_class` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `char_id` INT UNSIGNED NOT NULL,
    `class` SMALLINT UNSIGNED NOT NULL,
    `matches_played` INT UNSIGNED NOT NULL DEFAULT 0,
    `wins` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_kills` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_deaths` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_damage` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `total_healing` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_char_class` (`char_id`, `class`),
    INDEX `idx_class` (`class`),
    INDEX `idx_char_id` (`char_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 4: arena7x7_guild_ranking
-- Ranking de guildas
-- USADO POR: C++, PHP
-- =============================================================================

CREATE TABLE `arena7x7_guild_ranking` (
    `guild_id` INT UNSIGNED NOT NULL,
    `guild_name` VARCHAR(24) NOT NULL DEFAULT '',
    `wins` INT UNSIGNED NOT NULL DEFAULT 0,
    `losses` INT UNSIGNED NOT NULL DEFAULT 0,
    `ties` INT UNSIGNED NOT NULL DEFAULT 0,
    `matches_played` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_kills` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_deaths` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_assists` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_damage` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `total_healing` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `points` INT NOT NULL DEFAULT 1000,
    `active_players` INT UNSIGNED NOT NULL DEFAULT 0,
    `avg_match_duration` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Duração média em segundos',
    `last_match` DATETIME DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`guild_id`),
    INDEX `idx_guild_name` (`guild_name`),
    INDEX `idx_points` (`points` DESC),
    INDEX `idx_wins` (`wins` DESC),
    INDEX `idx_matches` (`matches_played` DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 5: arena7x7_matches
-- Partidas realizadas
-- USADO POR: C++, PHP
-- =============================================================================

CREATE TABLE `arena7x7_matches` (
    `match_id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `season` SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    `map_name` VARCHAR(24) NOT NULL DEFAULT '',
    `blue_guild_id` INT UNSIGNED NOT NULL DEFAULT 0,
    `blue_guild_name` VARCHAR(24) NOT NULL DEFAULT '',
    `red_guild_id` INT UNSIGNED NOT NULL DEFAULT 0,
    `red_guild_name` VARCHAR(24) NOT NULL DEFAULT '',
    `winner_team` TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=empate, 1=azul, 2=vermelho',
    `blue_score` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `red_score` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `status` TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=aguardando, 1=em andamento, 2=finalizada, 3=cancelada',
    `start_time` DATETIME DEFAULT NULL,
    `end_time` DATETIME DEFAULT NULL,
    `duration` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Duração em segundos',
    `duration_seconds` INT UNSIGNED NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`match_id`),
    INDEX `idx_season` (`season`),
    INDEX `idx_status` (`status`),
    INDEX `idx_start_time` (`start_time` DESC),
    INDEX `idx_created` (`created_at` DESC),
    INDEX `idx_blue_guild` (`blue_guild_id`),
    INDEX `idx_red_guild` (`red_guild_id`),
    INDEX `idx_winner` (`winner_team`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 6: arena7x7_match_players
-- Jogadores de cada partida (snapshot)
-- USADO POR: C++, PHP
-- =============================================================================

CREATE TABLE `arena7x7_match_players` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `char_id` INT UNSIGNED NOT NULL,
    `account_id` INT UNSIGNED NOT NULL DEFAULT 0,
    `char_name` VARCHAR(30) NOT NULL DEFAULT '',
    `team` TINYINT UNSIGNED NOT NULL COMMENT '1=azul, 2=vermelho',
    `job_class` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `base_level` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `guild_id` INT UNSIGNED NOT NULL DEFAULT 0,
    `guild_name` VARCHAR(24) NOT NULL DEFAULT '',
    `is_leader` TINYINT(1) NOT NULL DEFAULT 0,
    `is_deserter` TINYINT(1) NOT NULL DEFAULT 0,
    `is_winner` TINYINT(1) NOT NULL DEFAULT 0,
    `joined_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_match_char` (`match_id`, `char_id`),
    INDEX `idx_char_id` (`char_id`),
    INDEX `idx_guild_id` (`guild_id`),
    INDEX `idx_team` (`match_id`, `team`),
    INDEX `idx_account_id` (`account_id`),
    CONSTRAINT `fk_mp_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 7: arena7x7_match_stats
-- Estatísticas individuais por partida
-- USADO POR: C++, PHP
-- =============================================================================

CREATE TABLE `arena7x7_match_stats` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `char_id` INT UNSIGNED NOT NULL,
    `kills` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `deaths` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `assists` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `damage_done` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `damage_received` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `healing_done` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `healing_received` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `skills_used` INT UNSIGNED NOT NULL DEFAULT 0,
    `items_used` INT UNSIGNED NOT NULL DEFAULT 0,
    `top_damage` INT UNSIGNED NOT NULL DEFAULT 0,
    `best_streak` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `support_skills` INT UNSIGNED NOT NULL DEFAULT 0,
    `hp_potions` INT UNSIGNED NOT NULL DEFAULT 0,
    `sp_potions` INT UNSIGNED NOT NULL DEFAULT 0,
    `yellow_gems` INT UNSIGNED NOT NULL DEFAULT 0,
    `red_gems` INT UNSIGNED NOT NULL DEFAULT 0,
    `blue_gems` INT UNSIGNED NOT NULL DEFAULT 0,
    `poison_bottles` INT UNSIGNED NOT NULL DEFAULT 0,
    `sp_consumed` INT UNSIGNED NOT NULL DEFAULT 0,
    `zeny_consumed` INT UNSIGNED NOT NULL DEFAULT 0,
    `time_alive` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Tempo vivo em milissegundos',
    `critical_hits` INT UNSIGNED NOT NULL DEFAULT 0,
    `points_earned` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_match_char` (`match_id`, `char_id`),
    INDEX `idx_char_id` (`char_id`),
    INDEX `idx_damage_done` (`damage_done` DESC),
    INDEX `idx_kills` (`kills` DESC),
    CONSTRAINT `fk_ms_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 8: arena7x7_kills
-- Log de kills (IDs apenas)
-- USADO POR: C++, PHP
-- =============================================================================

CREATE TABLE `arena7x7_kills` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `killer_id` INT UNSIGNED NOT NULL,
    `victim_id` INT UNSIGNED NOT NULL,
    `kill_skill_id` SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '0=ataque normal',
    `kill_damage` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'Dano final que causou a morte',
    `assist1_id` INT UNSIGNED DEFAULT NULL,
    `assist2_id` INT UNSIGNED DEFAULT NULL,
    `assist3_id` INT UNSIGNED DEFAULT NULL,
    `killer_streak` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `timestamp` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_match` (`match_id`),
    INDEX `idx_killer` (`killer_id`),
    INDEX `idx_victim` (`victim_id`),
    INDEX `idx_timestamp` (`timestamp`),
    CONSTRAINT `fk_kills_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 9: arena7x7_kill_log
-- Log de kills com nomes (para exibição no site)
-- USADO POR: PHP
-- =============================================================================

CREATE TABLE `arena7x7_kill_log` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `killer_id` INT UNSIGNED NOT NULL,
    `killer_name` VARCHAR(30) NOT NULL DEFAULT '',
    `killer_class` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `victim_id` INT UNSIGNED NOT NULL,
    `victim_name` VARCHAR(30) NOT NULL DEFAULT '',
    `victim_class` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `skill_id` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `skill_name` VARCHAR(50) NOT NULL DEFAULT '',
    `final_damage` INT UNSIGNED NOT NULL DEFAULT 0,
    `assist1_id` INT UNSIGNED DEFAULT NULL,
    `assist1_name` VARCHAR(30) DEFAULT NULL,
    `assist2_id` INT UNSIGNED DEFAULT NULL,
    `assist2_name` VARCHAR(30) DEFAULT NULL,
    `timestamp` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_match` (`match_id`),
    INDEX `idx_killer` (`killer_id`),
    INDEX `idx_victim` (`victim_id`),
    CONSTRAINT `fk_killlog_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 10: arena7x7_damage_log
-- Log de dano detalhado
-- USADO POR: C++
-- =============================================================================

CREATE TABLE `arena7x7_damage_log` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `attacker_id` INT UNSIGNED NOT NULL,
    `target_id` INT UNSIGNED NOT NULL,
    `skill_id` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `damage` INT UNSIGNED NOT NULL DEFAULT 0,
    `is_critical` TINYINT(1) NOT NULL DEFAULT 0,
    `is_kill` TINYINT(1) NOT NULL DEFAULT 0,
    `timestamp` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_match` (`match_id`),
    INDEX `idx_attacker` (`attacker_id`),
    INDEX `idx_target` (`target_id`),
    CONSTRAINT `fk_dmglog_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 11: arena7x7_damage_by_skill
-- Dano agregado por skill
-- USADO POR: C++, PHP
-- =============================================================================

CREATE TABLE `arena7x7_damage_by_skill` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `char_id` INT UNSIGNED NOT NULL,
    `skill_id` SMALLINT UNSIGNED NOT NULL,
    `skill_name` VARCHAR(50) NOT NULL DEFAULT '',
    `total_damage` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `hit_count` INT UNSIGNED NOT NULL DEFAULT 0,
    `critical_count` INT UNSIGNED NOT NULL DEFAULT 0,
    `kill_count` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `max_damage` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_match_char_skill` (`match_id`, `char_id`, `skill_id`),
    INDEX `idx_char_id` (`char_id`),
    INDEX `idx_skill_id` (`skill_id`),
    CONSTRAINT `fk_dmgskill_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 12: arena7x7_damage_by_target
-- Dano agregado por alvo
-- USADO POR: C++, PHP
-- =============================================================================

CREATE TABLE `arena7x7_damage_by_target` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `attacker_id` INT UNSIGNED NOT NULL,
    `attacker_name` VARCHAR(30) NOT NULL DEFAULT '',
    `target_id` INT UNSIGNED NOT NULL,
    `target_name` VARCHAR(30) NOT NULL DEFAULT '',
    `skill_damage` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `normal_damage` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `total_damage` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `hit_count` INT UNSIGNED NOT NULL DEFAULT 0,
    `kill_count` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_match_attacker_target` (`match_id`, `attacker_id`, `target_id`),
    INDEX `idx_attacker` (`attacker_id`),
    INDEX `idx_target` (`target_id`),
    CONSTRAINT `fk_dmgtarget_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 13: arena7x7_support_log
-- Log de skills de suporte
-- USADO POR: C++
-- =============================================================================

CREATE TABLE `arena7x7_support_log` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `caster_id` INT UNSIGNED NOT NULL,
    `target_id` INT UNSIGNED NOT NULL,
    `skill_id` SMALLINT UNSIGNED NOT NULL,
    `support_type` TINYINT UNSIGNED NOT NULL COMMENT '1=heal, 2=buff, 3=dispell',
    `value` INT UNSIGNED NOT NULL DEFAULT 0,
    `timestamp` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_match` (`match_id`),
    INDEX `idx_caster` (`caster_id`),
    CONSTRAINT `fk_supportlog_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 14: arena7x7_support_by_target
-- Suporte agregado por alvo
-- USADO POR: C++, PHP
-- =============================================================================

CREATE TABLE `arena7x7_support_by_target` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `caster_id` INT UNSIGNED NOT NULL,
    `target_id` INT UNSIGNED NOT NULL,
    `total_healing` INT UNSIGNED NOT NULL DEFAULT 0,
    `buff_count` INT UNSIGNED NOT NULL DEFAULT 0,
    `skill_count` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_match_caster_target` (`match_id`, `caster_id`, `target_id`),
    INDEX `idx_caster` (`caster_id`),
    CONSTRAINT `fk_supporttarget_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 15: arena7x7_item_usage
-- Log de itens usados (estrutura antiga - C++)
-- USADO POR: C++
-- =============================================================================

CREATE TABLE `arena7x7_item_usage` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `char_id` INT UNSIGNED NOT NULL,
    `target_id` INT UNSIGNED NOT NULL DEFAULT 0,
    `item_id` INT UNSIGNED NOT NULL,
    `item_name` VARCHAR(50) NOT NULL DEFAULT '',
    `item_type` TINYINT UNSIGNED NOT NULL DEFAULT 0,
    `value` INT UNSIGNED NOT NULL DEFAULT 1,
    `timestamp` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_match` (`match_id`),
    INDEX `idx_char` (`char_id`),
    INDEX `idx_item` (`item_id`),
    CONSTRAINT `fk_itemusage_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 16: arena7x7_items_used
-- Itens usados agregados por jogador/partida
-- USADO POR: SQL (arena7x7.sql)
-- =============================================================================

CREATE TABLE `arena7x7_items_used` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `char_id` INT UNSIGNED NOT NULL,
    `char_name` VARCHAR(30) NOT NULL DEFAULT '',
    `item_id` INT UNSIGNED NOT NULL,
    `item_name` VARCHAR(50) NOT NULL DEFAULT '',
    `use_count` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_match_char_item` (`match_id`, `char_id`, `item_id`),
    INDEX `idx_char` (`char_id`),
    INDEX `idx_item` (`item_id`),
    CONSTRAINT `fk_itemsused_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 17: arena7x7_skill_log
-- Log detalhado de skills usadas
-- USADO POR: PHP
-- =============================================================================

CREATE TABLE `arena7x7_skill_log` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `timestamp` INT UNSIGNED NOT NULL DEFAULT 0,
    `caster_id` INT UNSIGNED NOT NULL,
    `caster_name` VARCHAR(30) NOT NULL DEFAULT '',
    `target_id` INT UNSIGNED NOT NULL DEFAULT 0,
    `target_name` VARCHAR(30) NOT NULL DEFAULT '',
    `skill_id` SMALLINT UNSIGNED NOT NULL,
    `skill_name` VARCHAR(50) NOT NULL DEFAULT '',
    `skill_level` SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    `damage` INT UNSIGNED NOT NULL DEFAULT 0,
    `hits` SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    `is_critical` TINYINT(1) NOT NULL DEFAULT 0,
    `is_kill` TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    INDEX `idx_match` (`match_id`),
    INDEX `idx_caster` (`caster_id`),
    INDEX `idx_skill` (`skill_id`),
    CONSTRAINT `fk_skilllog_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 18: arena7x7_item_log
-- Log detalhado de itens consumidos
-- USADO POR: PHP
-- =============================================================================

CREATE TABLE `arena7x7_item_log` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `timestamp` INT UNSIGNED NOT NULL DEFAULT 0,
    `char_id` INT UNSIGNED NOT NULL,
    `char_name` VARCHAR(30) NOT NULL DEFAULT '',
    `item_id` INT UNSIGNED NOT NULL,
    `item_name` VARCHAR(50) NOT NULL DEFAULT '',
    `amount` SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    `item_type` VARCHAR(20) NOT NULL DEFAULT '',
    `related_skill_id` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    INDEX `idx_match` (`match_id`),
    INDEX `idx_char` (`char_id`),
    INDEX `idx_item` (`item_id`),
    CONSTRAINT `fk_itemlog_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 19: arena7x7_attack_log
-- Log de ataques normais agregado
-- USADO POR: PHP
-- =============================================================================

CREATE TABLE `arena7x7_attack_log` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `attacker_id` INT UNSIGNED NOT NULL,
    `attacker_name` VARCHAR(30) NOT NULL DEFAULT '',
    `target_id` INT UNSIGNED NOT NULL,
    `target_name` VARCHAR(30) NOT NULL DEFAULT '',
    `total_damage` BIGINT NOT NULL DEFAULT 0,
    `hit_count` INT UNSIGNED NOT NULL DEFAULT 0,
    `critical_count` INT UNSIGNED NOT NULL DEFAULT 0,
    `miss_count` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_match_attacker_target` (`match_id`, `attacker_id`, `target_id`),
    INDEX `idx_attacker` (`attacker_id`),
    CONSTRAINT `fk_attacklog_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 20: arena7x7_skill_summary
-- Resumo de skills usadas por jogador por partida
-- USADO POR: C++, PHP
-- =============================================================================

CREATE TABLE `arena7x7_skill_summary` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `char_id` INT UNSIGNED NOT NULL,
    `char_name` VARCHAR(30) NOT NULL DEFAULT '',
    `skill_id` SMALLINT UNSIGNED NOT NULL,
    `skill_name` VARCHAR(50) NOT NULL DEFAULT '',
    `total_damage` BIGINT UNSIGNED NOT NULL DEFAULT 0,
    `total_hits` INT UNSIGNED NOT NULL DEFAULT 0,
    `use_count` INT UNSIGNED NOT NULL DEFAULT 0,
    `total_kills` INT UNSIGNED NOT NULL DEFAULT 0,
    `kills_with_skill` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `max_damage` INT UNSIGNED NOT NULL DEFAULT 0,
    `critical_hits` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_match_char_skill` (`match_id`, `char_id`, `skill_id`),
    INDEX `idx_char` (`char_id`),
    INDEX `idx_skill` (`skill_id`),
    CONSTRAINT `fk_skillsummary_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 21: arena7x7_item_summary
-- Resumo de itens consumidos por jogador por partida
-- USADO POR: PHP
-- =============================================================================

CREATE TABLE `arena7x7_item_summary` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `char_id` INT UNSIGNED NOT NULL,
    `char_name` VARCHAR(30) NOT NULL DEFAULT '',
    `item_id` INT UNSIGNED NOT NULL,
    `item_name` VARCHAR(50) NOT NULL DEFAULT '',
    `item_type` VARCHAR(20) NOT NULL DEFAULT '',
    `total_amount` INT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_match_char_item` (`match_id`, `char_id`, `item_id`),
    INDEX `idx_char` (`char_id`),
    INDEX `idx_item` (`item_id`),
    CONSTRAINT `fk_itemsummary_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 22: arena7x7_heal_log
-- Log de curas
-- USADO POR: PHP
-- =============================================================================

CREATE TABLE `arena7x7_heal_log` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `match_id` INT UNSIGNED NOT NULL,
    `healer_id` INT UNSIGNED NOT NULL,
    `healer_name` VARCHAR(30) NOT NULL DEFAULT '',
    `target_id` INT UNSIGNED NOT NULL,
    `target_name` VARCHAR(30) NOT NULL DEFAULT '',
    `skill_id` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `skill_name` VARCHAR(50) NOT NULL DEFAULT '',
    `heal_amount` INT UNSIGNED NOT NULL DEFAULT 0,
    `timestamp` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_match` (`match_id`),
    INDEX `idx_healer` (`healer_id`),
    CONSTRAINT `fk_heallog_match` FOREIGN KEY (`match_id`) REFERENCES `arena7x7_matches` (`match_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- TABELA 23: arena7x7_site_users
-- Usuários com acesso ao site
-- USADO POR: PHP
-- =============================================================================

CREATE TABLE `arena7x7_site_users` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `username` VARCHAR(50) NOT NULL,
    `password` VARCHAR(255) NOT NULL,
    `email` VARCHAR(100) DEFAULT NULL,
    `role` ENUM('admin', 'moderator', 'user') NOT NULL DEFAULT 'user',
    `char_id` INT UNSIGNED DEFAULT NULL COMMENT 'Vinculado ao personagem do jogo',
    `account_id` INT UNSIGNED DEFAULT NULL,
    `is_active` TINYINT(1) NOT NULL DEFAULT 1,
    `last_login` DATETIME DEFAULT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_username` (`username`),
    INDEX `idx_char_id` (`char_id`),
    INDEX `idx_account_id` (`account_id`),
    INDEX `idx_role` (`role`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Criar usuário admin padrão (senha: admin123)
INSERT INTO `arena7x7_site_users` (`username`, `password`, `email`, `role`) 
VALUES ('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin@arena7x7.com', 'admin');

-- =============================================================================
-- TABELA 24: arena7x7_site_config
-- Configurações do sistema
-- USADO POR: PHP
-- =============================================================================

CREATE TABLE `arena7x7_site_config` (
    `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `config_key` VARCHAR(50) NOT NULL,
    `config_value` TEXT,
    `config_type` ENUM('string', 'int', 'bool', 'json') NOT NULL DEFAULT 'string',
    `description` VARCHAR(255) DEFAULT NULL,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE INDEX `idx_key` (`config_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Inserir configurações padrão
INSERT INTO `arena7x7_site_config` (`config_key`, `config_value`, `config_type`, `description`) VALUES
('site_name', 'Arena 7x7', 'string', 'Nome do site'),
('site_description', 'Sistema de ranking e estatísticas Arena 7x7', 'string', 'Descrição do site'),
('matches_per_page', '20', 'int', 'Quantidade de partidas por página'),
('players_per_page', '50', 'int', 'Quantidade de jogadores por página no ranking'),
('enable_registration', '1', 'bool', 'Permitir registro de novos usuários'),
('maintenance_mode', '0', 'bool', 'Modo manutenção ativo');

-- =============================================================================
-- VIEWS ÚTEIS
-- =============================================================================

-- View: Top jogadores com KDA calculado
CREATE OR REPLACE VIEW `v_arena7x7_top_players` AS
SELECT 
    r.*,
    ROUND((r.total_kills + r.total_assists) / GREATEST(r.total_deaths, 1), 2) AS kda,
    ROUND((r.wins / GREATEST(r.matches_played, 1)) * 100, 1) AS win_rate,
    ROUND(r.total_kills / GREATEST(r.matches_played, 1), 2) AS avg_kills,
    ROUND(r.total_deaths / GREATEST(r.matches_played, 1), 2) AS avg_deaths
FROM `arena7x7_ranking` r
WHERE r.matches_played > 0
ORDER BY r.points DESC;

-- View: Top guildas com KDA calculado
CREATE OR REPLACE VIEW `v_arena7x7_top_guilds` AS
SELECT 
    gr.*,
    ROUND((gr.total_kills + gr.total_assists) / GREATEST(gr.total_deaths, 1), 2) AS kda,
    ROUND((gr.wins / GREATEST(gr.matches_played, 1)) * 100, 1) AS win_rate
FROM `arena7x7_guild_ranking` gr
WHERE gr.matches_played > 0
ORDER BY gr.points DESC;

-- View: Partidas recentes
CREATE OR REPLACE VIEW `v_arena7x7_recent_matches` AS
SELECT 
    m.*,
    TIMESTAMPDIFF(SECOND, m.start_time, COALESCE(m.end_time, NOW())) AS match_duration_calc,
    CASE m.winner_team 
        WHEN 1 THEN m.blue_guild_name 
        WHEN 2 THEN m.red_guild_name 
        ELSE 'Empate' 
    END AS winner_name
FROM `arena7x7_matches` m
WHERE m.status = 2
ORDER BY m.start_time DESC;

-- View: Ranking de jogadores simplificado
CREATE OR REPLACE VIEW `v_arena7x7_player_ranking` AS
SELECT 
    r.char_id,
    r.char_name,
    r.guild_id,
    r.guild_name,
    r.job_class,
    r.points,
    r.wins,
    r.losses,
    r.ties,
    r.matches_played,
    r.total_kills,
    r.total_deaths,
    r.total_assists,
    ROUND((r.total_kills + r.total_assists) / GREATEST(r.total_deaths, 1), 2) AS kda,
    ROUND(r.wins * 100.0 / GREATEST(r.matches_played, 1), 1) AS win_rate,
    r.total_damage_done AS total_damage,
    r.best_streak,
    r.last_match
FROM `arena7x7_ranking` r
ORDER BY r.points DESC;

-- View: Ranking de guilds simplificado
CREATE OR REPLACE VIEW `v_arena7x7_guild_ranking` AS
SELECT 
    g.guild_id,
    g.guild_name,
    g.points,
    g.wins,
    g.losses,
    g.ties,
    g.matches_played,
    ROUND(g.wins * 100.0 / GREATEST(g.matches_played, 1), 1) AS win_rate,
    g.total_kills,
    g.total_deaths,
    ROUND(g.total_kills / GREATEST(g.total_deaths, 1), 2) AS kd_ratio,
    g.total_damage,
    g.avg_match_duration,
    g.last_match
FROM `arena7x7_guild_ranking` g
ORDER BY g.points DESC;

-- =============================================================================
-- HABILITAR FOREIGN KEYS NOVAMENTE
-- =============================================================================

SET FOREIGN_KEY_CHECKS = 1;

-- =============================================================================
-- FIM DO SCHEMA
-- =============================================================================

SELECT '✅ Arena 7x7 - Schema completo criado com sucesso!' AS message;
SELECT CONCAT('��� Total de tabelas: ', COUNT(*)) AS info FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name LIKE 'arena7x7_%';
