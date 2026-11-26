-- =====================================================================
--  TERRAFIN - Crystals of Overworld  -  Esquema de base de datos
--  Motor: MySQL 8.0.16+ (InnoDB, utf8mb4)
--  Orden de ejecucion: 01_schema.sql -> 02_routines_triggers.sql -> 03_seed.sql
-- =====================================================================
DROP DATABASE IF EXISTS terrafin;
CREATE DATABASE terrafin CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE terrafin;

-- ---------- Usuarios y roles (autenticacion / autorizacion) ----------
CREATE TABLE roles (
  id   TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(20) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_roles_name (name)
) ENGINE=InnoDB;

CREATE TABLE users (
  id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  username      VARCHAR(30)  NOT NULL,
  email         VARCHAR(120) NOT NULL,
  password_hash VARCHAR(100) NOT NULL,           -- bcrypt, nunca texto plano
  role_id       TINYINT UNSIGNED NOT NULL DEFAULT 2,
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_login    TIMESTAMP NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_username (username),
  UNIQUE KEY uq_users_email (email),
  CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(id),
  CONSTRAINT ck_users_email CHECK (email LIKE '%_@_%._%')
) ENGINE=InnoDB;

-- ---------- Catalogos del juego ----------
CREATE TABLE locations (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name        VARCHAR(60) NOT NULL,
  description VARCHAR(255) NULL,
  type        ENUM('town','field','dungeon') NOT NULL,
  min_level   TINYINT UNSIGNED NOT NULL DEFAULT 1,
  map_file    VARCHAR(80) NOT NULL,              -- escena de Godot (.tscn)
  PRIMARY KEY (id),
  UNIQUE KEY uq_locations_name (name),
  CONSTRAINT ck_locations_level CHECK (min_level BETWEEN 1 AND 99)
) ENGINE=InnoDB;

CREATE TABLE character_classes (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name             VARCHAR(30) NOT NULL,
  description      VARCHAR(255) NULL,
  base_hp          INT UNSIGNED NOT NULL,
  base_mp          INT UNSIGNED NOT NULL,
  base_attack      INT UNSIGNED NOT NULL,
  base_defense     INT UNSIGNED NOT NULL,
  base_magic       INT UNSIGNED NOT NULL,
  base_speed       INT UNSIGNED NOT NULL,
  growth_hp        INT UNSIGNED NOT NULL,
  growth_mp        INT UNSIGNED NOT NULL,
  growth_attack    INT UNSIGNED NOT NULL,
  growth_defense   INT UNSIGNED NOT NULL,
  growth_magic     INT UNSIGNED NOT NULL,
  growth_speed     INT UNSIGNED NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_classes_name (name),
  CONSTRAINT ck_classes_base CHECK (base_hp > 0)
) ENGINE=InnoDB;

CREATE TABLE skills (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name        VARCHAR(40) NOT NULL,
  type        ENUM('physical','magic','heal','buff') NOT NULL,
  element     ENUM('none','fire','ice','lightning','holy','dark') NOT NULL DEFAULT 'none',
  power       SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  mp_cost     SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  description VARCHAR(255) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_skills_name (name)
) ENGINE=InnoDB;

CREATE TABLE class_skills (                       -- N:M clase <-> habilidad
  class_id       INT UNSIGNED NOT NULL,
  skill_id       INT UNSIGNED NOT NULL,
  required_level TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PRIMARY KEY (class_id, skill_id),
  KEY idx_class_skills_skill (skill_id),
  CONSTRAINT fk_cs_class FOREIGN KEY (class_id) REFERENCES character_classes(id) ON DELETE CASCADE,
  CONSTRAINT fk_cs_skill FOREIGN KEY (skill_id) REFERENCES skills(id) ON DELETE CASCADE,
  CONSTRAINT ck_cs_level CHECK (required_level BETWEEN 1 AND 99)
) ENGINE=InnoDB;

CREATE TABLE items (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name        VARCHAR(50) NOT NULL,
  type        ENUM('consumable','weapon','armor','accessory','key') NOT NULL,
  rarity      ENUM('common','rare','epic') NOT NULL DEFAULT 'common',
  description VARCHAR(255) NULL,
  price       INT UNSIGNED NOT NULL DEFAULT 0,
  heal_hp     INT UNSIGNED NOT NULL DEFAULT 0,
  heal_mp     INT UNSIGNED NOT NULL DEFAULT 0,
  bonus_attack  SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  bonus_defense SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  bonus_magic   SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  bonus_speed   SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (id),
  UNIQUE KEY uq_items_name (name),
  KEY idx_items_type (type)
) ENGINE=InnoDB;

CREATE TABLE enemies (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name         VARCHAR(50) NOT NULL,
  level        TINYINT UNSIGNED NOT NULL,
  hp           INT UNSIGNED NOT NULL,
  attack       INT UNSIGNED NOT NULL,
  defense      INT UNSIGNED NOT NULL,
  magic        INT UNSIGNED NOT NULL,
  speed        INT UNSIGNED NOT NULL,
  exp_reward   INT UNSIGNED NOT NULL,
  gold_reward  INT UNSIGNED NOT NULL,
  is_boss      BOOLEAN NOT NULL DEFAULT FALSE,
  sprite       VARCHAR(80) NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_enemies_name (name),
  KEY idx_enemies_level (level),
  CONSTRAINT ck_enemies_level CHECK (level BETWEEN 1 AND 99)
) ENGINE=InnoDB;

CREATE TABLE enemy_spawns (                       -- N:M zona <-> enemigo
  location_id INT UNSIGNED NOT NULL,
  enemy_id    INT UNSIGNED NOT NULL,
  spawn_rate  TINYINT UNSIGNED NOT NULL DEFAULT 50,   -- % relativo
  PRIMARY KEY (location_id, enemy_id),
  KEY idx_spawns_enemy (enemy_id),
  CONSTRAINT fk_sp_loc   FOREIGN KEY (location_id) REFERENCES locations(id) ON DELETE CASCADE,
  CONSTRAINT fk_sp_enemy FOREIGN KEY (enemy_id)    REFERENCES enemies(id)   ON DELETE CASCADE,
  CONSTRAINT ck_spawn_rate CHECK (spawn_rate BETWEEN 1 AND 100)
) ENGINE=InnoDB;

-- ---------- Datos de jugador ----------
CREATE TABLE characters (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id     INT UNSIGNED NOT NULL,
  class_id    INT UNSIGNED NOT NULL,
  location_id INT UNSIGNED NOT NULL DEFAULT 1,
  name        VARCHAR(30) NOT NULL,
  level       TINYINT UNSIGNED NOT NULL DEFAULT 1,
  exp         INT UNSIGNED NOT NULL DEFAULT 0,    -- exp acumulada en el nivel actual
  gold        INT UNSIGNED NOT NULL DEFAULT 100,
  max_hp      INT UNSIGNED NOT NULL,
  max_mp      INT UNSIGNED NOT NULL,
  current_hp  INT UNSIGNED NOT NULL,
  current_mp  INT UNSIGNED NOT NULL,
  attack      INT UNSIGNED NOT NULL,
  defense     INT UNSIGNED NOT NULL,
  magic       INT UNSIGNED NOT NULL,
  speed       INT UNSIGNED NOT NULL,
  created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_characters_user_name (user_id, name),
  KEY idx_characters_class (class_id),
  KEY idx_characters_location (location_id),
  KEY idx_characters_level (level DESC),          -- ranking
  CONSTRAINT fk_ch_user  FOREIGN KEY (user_id)     REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_ch_class FOREIGN KEY (class_id)    REFERENCES character_classes(id),
  CONSTRAINT fk_ch_loc   FOREIGN KEY (location_id) REFERENCES locations(id),
  CONSTRAINT ck_ch_level CHECK (level BETWEEN 1 AND 99),
  CONSTRAINT ck_ch_hp    CHECK (current_hp <= max_hp),
  CONSTRAINT ck_ch_mp    CHECK (current_mp <= max_mp)
) ENGINE=InnoDB;

CREATE TABLE inventory (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  character_id INT UNSIGNED NOT NULL,
  item_id      INT UNSIGNED NOT NULL,
  quantity     SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  equipped     BOOLEAN NOT NULL DEFAULT FALSE,
  PRIMARY KEY (id),
  UNIQUE KEY uq_inventory_char_item (character_id, item_id),
  KEY idx_inventory_item (item_id),
  CONSTRAINT fk_inv_char FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE CASCADE,
  CONSTRAINT fk_inv_item FOREIGN KEY (item_id)      REFERENCES items(id),
  CONSTRAINT ck_inv_qty  CHECK (quantity BETWEEN 1 AND 99)
) ENGINE=InnoDB;

CREATE TABLE battles (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  character_id INT UNSIGNED NOT NULL,
  enemy_id     INT UNSIGNED NOT NULL,
  location_id  INT UNSIGNED NOT NULL,
  result       ENUM('victory','defeat','fled') NOT NULL,
  turns        SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  exp_gained   INT UNSIGNED NOT NULL DEFAULT 0,
  gold_gained  INT UNSIGNED NOT NULL DEFAULT 0,
  started_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_battles_char_date (character_id, started_at),
  KEY idx_battles_enemy (enemy_id),
  KEY idx_battles_location (location_id),
  CONSTRAINT fk_bt_char  FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE CASCADE,
  CONSTRAINT fk_bt_enemy FOREIGN KEY (enemy_id)     REFERENCES enemies(id),
  CONSTRAINT fk_bt_loc   FOREIGN KEY (location_id)  REFERENCES locations(id)
) ENGINE=InnoDB;

CREATE TABLE quests (
  id             INT UNSIGNED NOT NULL AUTO_INCREMENT,
  title          VARCHAR(80) NOT NULL,
  description    VARCHAR(255) NULL,
  location_id    INT UNSIGNED NOT NULL,
  required_level TINYINT UNSIGNED NOT NULL DEFAULT 1,
  goal_count     SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  reward_exp     INT UNSIGNED NOT NULL DEFAULT 0,
  reward_gold    INT UNSIGNED NOT NULL DEFAULT 0,
  reward_item_id INT UNSIGNED NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_quests_title (title),
  KEY idx_quests_level (required_level),
  KEY idx_quests_location (location_id),
  KEY idx_quests_reward_item (reward_item_id),
  CONSTRAINT fk_q_loc  FOREIGN KEY (location_id)    REFERENCES locations(id),
  CONSTRAINT fk_q_item FOREIGN KEY (reward_item_id) REFERENCES items(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE character_quests (                   -- N:M personaje <-> mision
  character_id INT UNSIGNED NOT NULL,
  quest_id     INT UNSIGNED NOT NULL,
  status       ENUM('active','completed','failed') NOT NULL DEFAULT 'active',
  progress     SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  started_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  completed_at TIMESTAMP NULL,
  PRIMARY KEY (character_id, quest_id),
  KEY idx_cq_quest (quest_id),
  KEY idx_cq_status (status),
  CONSTRAINT fk_cq_char  FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE CASCADE,
  CONSTRAINT fk_cq_quest FOREIGN KEY (quest_id)     REFERENCES quests(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE achievements (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  code        VARCHAR(30) NOT NULL,
  name        VARCHAR(60) NOT NULL,
  description VARCHAR(255) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_achievements_code (code)
) ENGINE=InnoDB;

CREATE TABLE user_achievements (                  -- N:M usuario <-> logro
  user_id        INT UNSIGNED NOT NULL,
  achievement_id INT UNSIGNED NOT NULL,
  unlocked_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, achievement_id),
  KEY idx_ua_achievement (achievement_id),
  CONSTRAINT fk_ua_user FOREIGN KEY (user_id)        REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_ua_ach  FOREIGN KEY (achievement_id) REFERENCES achievements(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE save_games (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  character_id INT UNSIGNED NOT NULL,
  slot         TINYINT UNSIGNED NOT NULL,
  play_time_s  INT UNSIGNED NOT NULL DEFAULT 0,
  save_data    JSON NOT NULL,                     -- posicion, flags de historia...
  saved_at     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_save_char_slot (character_id, slot),
  CONSTRAINT fk_sg_char FOREIGN KEY (character_id) REFERENCES characters(id) ON DELETE CASCADE,
  CONSTRAINT ck_sg_slot CHECK (slot BETWEEN 1 AND 3)
) ENGINE=InnoDB;

-- ---------- Auditoria (rellenada por trigger) ----------
CREATE TABLE character_audit (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  character_id INT UNSIGNED NOT NULL,
  old_level    TINYINT UNSIGNED NOT NULL,
  new_level    TINYINT UNSIGNED NOT NULL,
  changed_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_audit_char (character_id, changed_at)
) ENGINE=InnoDB;

-- ---------- Vista de ranking ----------
CREATE VIEW v_leaderboard AS
SELECT ch.id AS character_id, ch.name AS character_name, u.username,
       cl.name AS class_name, ch.level, ch.exp,
       COUNT(CASE WHEN b.result = 'victory' THEN 1 END) AS victories
FROM characters ch
JOIN users u ON u.id = ch.user_id
JOIN character_classes cl ON cl.id = ch.class_id
LEFT JOIN battles b ON b.character_id = ch.id
GROUP BY ch.id, ch.name, u.username, cl.name, ch.level, ch.exp
ORDER BY ch.level DESC, ch.exp DESC;
