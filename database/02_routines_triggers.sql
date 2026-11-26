-- =====================================================================
--  TERRAFIN  -  Funciones, procedimientos y triggers (integridad)
--  Ejecutar DESPUES de 01_schema.sql
-- =====================================================================
USE terrafin;
DELIMITER $$

-- ---------------------------------------------------------------------
-- FUNCION: experiencia necesaria para pasar del nivel p_level al siguiente
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_exp_to_next(p_level TINYINT UNSIGNED)
RETURNS INT UNSIGNED
DETERMINISTIC NO SQL
BEGIN
  RETURN FLOOR(100 * POW(p_level, 1.5));
END$$

-- ---------------------------------------------------------------------
-- PROCEDIMIENTO: sumar experiencia y subir de nivel (con crecimiento por clase)
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_add_exp(IN p_character_id INT UNSIGNED, IN p_exp INT UNSIGNED)
BEGIN
  DECLARE v_level      TINYINT UNSIGNED;
  DECLARE v_orig_level TINYINT UNSIGNED;
  DECLARE v_exp        INT UNSIGNED;
  DECLARE v_needed     INT UNSIGNED;
  DECLARE v_gain       INT UNSIGNED DEFAULT 0;
  DECLARE g_hp INT UNSIGNED; DECLARE g_mp INT UNSIGNED; DECLARE g_atk INT UNSIGNED;
  DECLARE g_def INT UNSIGNED; DECLARE g_mag INT UNSIGNED; DECLARE g_spd INT UNSIGNED;

  SELECT c.level, c.exp, cl.growth_hp, cl.growth_mp, cl.growth_attack,
         cl.growth_defense, cl.growth_magic, cl.growth_speed
    INTO v_level, v_exp, g_hp, g_mp, g_atk, g_def, g_mag, g_spd
    FROM characters c JOIN character_classes cl ON cl.id = c.class_id
   WHERE c.id = p_character_id;

  IF v_level IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Personaje no encontrado';
  END IF;

  SET v_orig_level = v_level;
  SET v_exp        = v_exp + p_exp;
  SET v_needed     = fn_exp_to_next(v_level);

  WHILE v_exp >= v_needed AND v_level < 99 DO
    SET v_exp    = v_exp - v_needed;
    SET v_level  = v_level + 1;
    SET v_gain   = v_gain + 1;
    SET v_needed = fn_exp_to_next(v_level);
  END WHILE;

  IF v_level = 99 THEN SET v_exp = 0; END IF;

  UPDATE characters
     SET level      = v_level,
         exp        = v_exp,
         max_hp     = max_hp + v_gain * g_hp,
         max_mp     = max_mp + v_gain * g_mp,
         -- MySQL evalua las asignaciones de izquierda a derecha: max_hp/max_mp ya son los nuevos
         current_hp = IF(v_gain > 0, max_hp, current_hp),
         current_mp = IF(v_gain > 0, max_mp, current_mp),
         attack     = attack  + v_gain * g_atk,
         defense    = defense + v_gain * g_def,
         magic      = magic   + v_gain * g_mag,
         speed      = speed   + v_gain * g_spd
   WHERE id = p_character_id;
END$$

-- ---------------------------------------------------------------------
-- PROCEDIMIENTO: crear personaje con las estadisticas base de su clase
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_create_character(IN p_user_id INT UNSIGNED,
                                     IN p_class_id INT UNSIGNED,
                                     IN p_name VARCHAR(30))
BEGIN
  DECLARE v_new_id INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  INSERT INTO characters (user_id, class_id, name, max_hp, max_mp, current_hp, current_mp,
                          attack, defense, magic, speed)
  SELECT p_user_id, cl.id, p_name, cl.base_hp, cl.base_mp, cl.base_hp, cl.base_mp,
         cl.base_attack, cl.base_defense, cl.base_magic, cl.base_speed
    FROM character_classes cl WHERE cl.id = p_class_id;

  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Clase inexistente';
  END IF;

  SET v_new_id = LAST_INSERT_ID();
  INSERT INTO inventory (character_id, item_id, quantity) VALUES (v_new_id, 1, 3); -- 3 pociones
  COMMIT;
  SELECT v_new_id AS character_id;
END$$

-- ---------------------------------------------------------------------
-- PROCEDIMIENTO: usar un objeto consumible (transaccional)
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_use_item(IN p_character_id INT UNSIGNED, IN p_item_id INT UNSIGNED)
BEGIN
  DECLARE v_qty  INT UNSIGNED;
  DECLARE v_type VARCHAR(20);
  DECLARE v_hp   INT UNSIGNED;
  DECLARE v_mp   INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  SELECT i.quantity, it.type, it.heal_hp, it.heal_mp
    INTO v_qty, v_type, v_hp, v_mp
    FROM inventory i JOIN items it ON it.id = i.item_id
   WHERE i.character_id = p_character_id AND i.item_id = p_item_id
   FOR UPDATE;

  IF v_qty IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El personaje no posee ese objeto';
  END IF;
  IF v_type <> 'consumable' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El objeto no es consumible';
  END IF;

  UPDATE characters
     SET current_hp = LEAST(max_hp, current_hp + v_hp),
         current_mp = LEAST(max_mp, current_mp + v_mp)
   WHERE id = p_character_id;

  IF v_qty = 1 THEN
    DELETE FROM inventory WHERE character_id = p_character_id AND item_id = p_item_id;
  ELSE
    UPDATE inventory SET quantity = quantity - 1
     WHERE character_id = p_character_id AND item_id = p_item_id;
  END IF;
  COMMIT;
END$$

-- ---------------------------------------------------------------------
-- PROCEDIMIENTO: comprar objetos (valida oro y limite de 99 unidades)
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_buy_item(IN p_character_id INT UNSIGNED, IN p_item_id INT UNSIGNED,
                             IN p_qty SMALLINT UNSIGNED)
BEGIN
  DECLARE v_gold  INT UNSIGNED;
  DECLARE v_price INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  IF p_qty IS NULL OR p_qty < 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cantidad no valida';
  END IF;

  START TRANSACTION;
  SELECT gold INTO v_gold FROM characters WHERE id = p_character_id FOR UPDATE;
  SELECT price INTO v_price FROM items WHERE id = p_item_id;

  IF v_gold IS NULL OR v_price IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Personaje u objeto inexistente';
  END IF;
  IF v_gold < v_price * p_qty THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Oro insuficiente';
  END IF;

  UPDATE characters SET gold = gold - v_price * p_qty WHERE id = p_character_id;
  INSERT INTO inventory (character_id, item_id, quantity)
  VALUES (p_character_id, p_item_id, p_qty)
  ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity);  -- CHECK <=99 protege el limite
  COMMIT;
END$$

-- ---------------------------------------------------------------------
-- PROCEDIMIENTO: completar mision y entregar recompensas
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_complete_quest(IN p_character_id INT UNSIGNED, IN p_quest_id INT UNSIGNED)
BEGIN
  DECLARE v_status   VARCHAR(10);
  DECLARE v_progress SMALLINT UNSIGNED;
  DECLARE v_goal     SMALLINT UNSIGNED;
  DECLARE v_exp      INT UNSIGNED;
  DECLARE v_gold     INT UNSIGNED;
  DECLARE v_item     INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  SELECT cq.status, cq.progress, q.goal_count, q.reward_exp, q.reward_gold, q.reward_item_id
    INTO v_status, v_progress, v_goal, v_exp, v_gold, v_item
    FROM character_quests cq JOIN quests q ON q.id = cq.quest_id
   WHERE cq.character_id = p_character_id AND cq.quest_id = p_quest_id
   FOR UPDATE;

  IF v_status IS NULL OR v_status <> 'active' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'La mision no esta activa';
  END IF;
  IF v_progress < v_goal THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Objetivos de la mision sin completar';
  END IF;

  UPDATE character_quests SET status = 'completed'
   WHERE character_id = p_character_id AND quest_id = p_quest_id;
  UPDATE characters SET gold = gold + v_gold WHERE id = p_character_id;
  CALL sp_add_exp(p_character_id, v_exp);

  IF v_item IS NOT NULL THEN
    INSERT INTO inventory (character_id, item_id, quantity)
    VALUES (p_character_id, v_item, 1)
    ON DUPLICATE KEY UPDATE quantity = LEAST(99, quantity + 1);
  END IF;
  COMMIT;
END$$

-- =====================================================================
--  TRIGGERS
-- =====================================================================

-- Maximo 3 personajes por usuario
CREATE TRIGGER trg_characters_bi BEFORE INSERT ON characters
FOR EACH ROW
BEGIN
  DECLARE v_count INT;
  SELECT COUNT(*) INTO v_count FROM characters WHERE user_id = NEW.user_id;
  IF v_count >= 3 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Maximo 3 personajes por usuario';
  END IF;
  IF NEW.current_hp > NEW.max_hp THEN SET NEW.current_hp = NEW.max_hp; END IF;
  IF NEW.current_mp > NEW.max_mp THEN SET NEW.current_mp = NEW.max_mp; END IF;
END$$

-- El nivel nunca baja; HP/MP se mantienen dentro de [0, max]
CREATE TRIGGER trg_characters_bu BEFORE UPDATE ON characters
FOR EACH ROW
BEGIN
  IF NEW.level < OLD.level THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El nivel de un personaje no puede disminuir';
  END IF;
  IF NEW.current_hp > NEW.max_hp THEN SET NEW.current_hp = NEW.max_hp; END IF;
  IF NEW.current_mp > NEW.max_mp THEN SET NEW.current_mp = NEW.max_mp; END IF;
END$$

-- Auditoria de subidas de nivel
CREATE TRIGGER trg_characters_au AFTER UPDATE ON characters
FOR EACH ROW
BEGIN
  IF NEW.level <> OLD.level THEN
    INSERT INTO character_audit (character_id, old_level, new_level)
    VALUES (NEW.id, OLD.level, NEW.level);
  END IF;
END$$

-- Inventario: solo se puede equipar equipamiento y un arma/armadura a la vez
CREATE TRIGGER trg_inventory_bi BEFORE INSERT ON inventory
FOR EACH ROW
BEGIN
  DECLARE v_type VARCHAR(20);
  DECLARE v_c INT;
  IF NEW.equipped = 1 THEN
    SELECT type INTO v_type FROM items WHERE id = NEW.item_id;
    IF v_type IN ('consumable','key') THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Este tipo de objeto no se puede equipar';
    END IF;
    IF v_type IN ('weapon','armor') THEN
      SELECT COUNT(*) INTO v_c FROM inventory inv JOIN items i ON i.id = inv.item_id
       WHERE inv.character_id = NEW.character_id AND inv.equipped = 1 AND i.type = v_type;
      IF v_c > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya hay un objeto de ese tipo equipado';
      END IF;
    END IF;
  END IF;
END$$

CREATE TRIGGER trg_inventory_bu BEFORE UPDATE ON inventory
FOR EACH ROW
BEGIN
  DECLARE v_type VARCHAR(20);
  DECLARE v_c INT;
  IF NEW.equipped = 1 AND OLD.equipped = 0 THEN
    SELECT type INTO v_type FROM items WHERE id = NEW.item_id;
    IF v_type IN ('consumable','key') THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Este tipo de objeto no se puede equipar';
    END IF;
    IF v_type IN ('weapon','armor') THEN
      SELECT COUNT(*) INTO v_c FROM inventory inv JOIN items i ON i.id = inv.item_id
       WHERE inv.character_id = NEW.character_id AND inv.equipped = 1
         AND i.type = v_type AND inv.id <> NEW.id;
      IF v_c > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ya hay un objeto de ese tipo equipado';
      END IF;
    END IF;
  END IF;
END$$

-- Misiones: una mision completada no puede reabrirse; se sella la fecha
CREATE TRIGGER trg_cquests_bu BEFORE UPDATE ON character_quests
FOR EACH ROW
BEGIN
  IF OLD.status = 'completed' AND NEW.status <> 'completed' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Una mision completada no puede reabrirse';
  END IF;
  IF NEW.status = 'completed' AND OLD.status <> 'completed' THEN
    SET NEW.completed_at = NOW();
  END IF;
END$$

-- Combates: una victoria concede automaticamente experiencia y oro
CREATE TRIGGER trg_battles_ai AFTER INSERT ON battles
FOR EACH ROW
BEGIN
  IF NEW.result = 'victory' THEN
    UPDATE characters SET gold = gold + NEW.gold_gained WHERE id = NEW.character_id;
    CALL sp_add_exp(NEW.character_id, NEW.exp_gained);
  END IF;
END$$

DELIMITER ;
