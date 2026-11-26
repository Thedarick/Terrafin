-- =====================================================================
--  TERRAFIN  -  Datos de prueba
--  Ejecutar DESPUES de 01_schema.sql y 02_routines_triggers.sql
--  Contrasenas de prueba:  admin -> Admin123!   |  resto -> Player123!
--  NOTA: los INSERT de 'battles' disparan trg_battles_ai, que suma exp/oro
--        automaticamente (demuestra el trigger).
-- =====================================================================
USE terrafin;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO roles (id, name) VALUES (1,'ADMIN'),(2,'PLAYER');

INSERT INTO users (id, username, email, password_hash, role_id) VALUES
(1,'admin','admin@terrafin.dev','$2b$12$QimPTsTNagR.gcApHft25.gmy9pN/4KwQVax3sujBM1TINbI0CceC',1),
(2,'lunaria','lunaria@example.com','$2b$12$o1MyJtaQERJBOECgsmjpoeLSvQ9PisxtRehs7X.3E6kD4LCL3fgNi',2),
(3,'kaelthas','kael@example.com','$2b$12$o1MyJtaQERJBOECgsmjpoeLSvQ9PisxtRehs7X.3E6kD4LCL3fgNi',2),
(4,'testplayer','test@example.com','$2b$12$o1MyJtaQERJBOECgsmjpoeLSvQ9PisxtRehs7X.3E6kD4LCL3fgNi',2);

INSERT INTO locations (id,name,description,type,min_level,map_file) VALUES
(1,'Aldea de Lumara','Pacifica aldea natal con tienda y posada.','town',1,'lumara.tscn'),
(2,'Bosque Susurrante','Bosque denso habitado por criaturas salvajes.','field',1,'bosque.tscn'),
(3,'Cuevas de Cristal','Cavernas donde brillan los cristales de Overworld.','dungeon',3,'cuevas.tscn'),
(4,'Ciudad de Valmora','Capital comercial del reino.','town',2,'valmora.tscn'),
(5,'Torre del Eco','Antigua torre que guarda el secreto del cristal.','dungeon',8,'torre.tscn');

INSERT INTO character_classes (id,name,description,base_hp,base_mp,base_attack,base_defense,base_magic,base_speed,growth_hp,growth_mp,growth_attack,growth_defense,growth_magic,growth_speed) VALUES
(1,'Guerrero','Combatiente cuerpo a cuerpo con alta defensa y vida.',120,20,14,12,4,8,14,2,3,2,1,1),
(2,'Hechicero','Maestro de la magia ofensiva elemental; fragil pero devastador.',80,60,5,5,15,9,8,7,1,1,3,1),
(3,'Clérigo','Sanador y apoyo del grupo con magia sagrada.',95,55,6,8,12,7,10,6,1,2,2,1),
(4,'Pícaro','Agil y rapido; ataca primero y roba objetos.',90,30,11,7,5,15,9,3,2,1,1,3),
(5,'Lancero','Guerrero de salto y ataques de largo alcance.',110,25,13,10,4,10,12,3,3,2,1,2);

INSERT INTO skills (id,name,type,element,power,mp_cost,description) VALUES
(1,'Golpe Fuerte','physical','none',20,3,'Ataque contundente.'),
(2,'Tajo Giratorio','physical','none',35,8,'Golpea a todos los enemigos.'),
(3,'Bola de Fuego','magic','fire',30,6,'Esfera de fuego.'),
(4,'Rayo','magic','lightning',40,10,'Descarga electrica.'),
(5,'Hielo','magic','ice',30,6,'Lanza de hielo.'),
(6,'Curación','heal','holy',40,5,'Restaura HP a un aliado.'),
(7,'Cura Mayor','heal','holy',90,12,'Restaura gran cantidad de HP.'),
(8,'Robo','physical','none',15,2,'Ataque que puede robar un objeto.'),
(9,'Puñalada Trasera','physical','dark',45,9,'Golpe critico por la espalda.'),
(10,'Salto del Dragón','physical','none',50,10,'Salta y cae sobre el enemigo.'),
(11,'Escudo Divino','buff','holy',0,7,'Aumenta la defensa del grupo.'),
(12,'Lanzada Rápida','physical','none',25,4,'Estocada veloz.');

INSERT INTO class_skills (class_id,skill_id,required_level) VALUES
(1,1,1),(1,2,5),(1,11,10),(2,3,1),(2,5,3),(2,4,8),(3,6,1),(3,11,4),(3,7,9),(4,8,1),(4,9,6),(5,12,1),(5,10,7);

INSERT INTO items (id,name,type,rarity,description,price,heal_hp,heal_mp,bonus_attack,bonus_defense,bonus_magic,bonus_speed) VALUES
(1,'Poción','consumable','common','Restaura 50 HP.',30,50,0,0,0,0,0),
(2,'Éter','consumable','common','Restaura 30 MP.',80,0,30,0,0,0,0),
(3,'Poción Alta','consumable','rare','Restaura 150 HP.',100,150,0,0,0,0,0),
(4,'Tienda de Campaña','consumable','rare','Restaura 100 HP y 50 MP.',200,100,50,0,0,0,0),
(5,'Espada de Hierro','weapon','common','Espada basica.',150,0,0,8,0,0,0),
(6,'Bastón de Roble','weapon','common','Bastón que amplifica la magia.',140,0,0,1,0,8,0),
(7,'Daga Afilada','weapon','common','Ligera y rapida.',120,0,0,5,0,0,3),
(8,'Lanza de Acero','weapon','rare','Lanza de largo alcance.',260,0,0,9,1,0,1),
(9,'Túnica de Lino','armor','common','Ropa ligera de mago.',90,0,0,0,4,2,0),
(10,'Armadura de Cuero','armor','common','Proteccion basica.',130,0,0,0,6,0,0),
(11,'Amuleto de Cristal','accessory','epic','Reliquia de las cuevas.',500,0,0,0,1,3,0),
(12,'Llave de la Torre','key','epic','Abre la puerta de la Torre del Eco.',0,0,0,0,0,0,0);

INSERT INTO enemies (id,name,level,hp,attack,defense,magic,speed,exp_reward,gold_reward,is_boss,sprite) VALUES
(1,'Slime Verde',1,30,6,2,0,3,15,8,0,'slime_green.png'),
(2,'Lobo Gris',2,45,9,4,0,9,28,14,0,'wolf_grey.png'),
(3,'Murciélago de Cueva',3,38,10,3,2,12,35,18,0,'bat_cave.png'),
(4,'Goblin Saqueador',3,60,12,6,1,8,45,30,0,'goblin.png'),
(5,'Golem de Cristal',5,140,18,14,6,3,110,60,0,'golem_crystal.png'),
(6,'Espectro',6,95,14,5,20,10,130,70,0,'ghost.png'),
(7,'Caballero Corrupto',8,220,26,18,8,9,240,140,0,'knight_dark.png'),
(8,'Guardián de la Torre',10,800,35,20,25,10,1000,600,1,'boss_guardian.png');

INSERT INTO enemy_spawns (location_id,enemy_id,spawn_rate) VALUES
(2,1,60),(2,2,40),(3,3,50),(3,4,30),(3,5,20),(5,6,45),(5,7,40),(5,8,5);

INSERT INTO characters (id,user_id,class_id,location_id,name,level,exp,gold,max_hp,max_mp,current_hp,current_mp,attack,defense,magic,speed) VALUES
(1,2,2,2,'Aria',5,120,350,112,88,112,88,9,9,27,13),
(2,2,1,1,'Bran',3,40,180,148,24,148,24,20,16,6,10),
(3,3,3,4,'Selene',4,210,520,125,73,125,73,9,14,18,10),
(4,3,5,3,'Dorian',6,95,740,170,40,170,40,28,20,9,20),
(5,4,4,1,'Zed',2,15,90,99,33,99,33,13,8,6,18);

INSERT INTO inventory (character_id,item_id,quantity,equipped) VALUES
(1,1,5,0),(1,2,2,0),(1,6,1,1),(1,9,1,1),
(2,1,3,0),(2,5,1,1),(2,10,1,1),
(3,1,4,0),(3,3,1,0),(3,6,1,1),(3,9,1,1),
(4,1,2,0),(4,8,1,1),(4,10,1,1),(4,11,1,0),
(5,1,3,0),(5,7,1,1);

INSERT INTO quests (id,title,description,location_id,required_level,goal_count,reward_exp,reward_gold,reward_item_id) VALUES
(1,'Plaga en el bosque','Elimina 3 slimes del Bosque Susurrante.',2,1,3,80,50,1),
(2,'Cristales perdidos','Recupera 5 fragmentos de cristal en las cuevas.',3,3,5,200,120,11),
(3,'El mensajero de Valmora','Entrega la carta al alcalde de Valmora.',4,2,1,60,40,NULL),
(4,'Lobos del bosque','Derrota a 4 lobos grises.',2,2,4,120,70,2),
(5,'Secreto de la Torre','Alcanza la cima de la Torre del Eco.',5,8,1,500,300,12);

INSERT INTO character_quests (character_id,quest_id,status,progress,started_at,completed_at) VALUES
(1,1,'active',2,NOW(),NULL),
(1,4,'completed',4,NOW(),NOW()),
(2,1,'completed',3,NOW(),NOW()),
(4,2,'active',3,NOW(),NULL),
(3,3,'active',0,NOW(),NULL);

INSERT INTO achievements (id,code,name,description) VALUES
(1,'FIRST_BLOOD','Primera sangre','Gana tu primer combate.'),
(2,'LEVEL_5','Aventurero','Alcanza el nivel 5.'),
(3,'LEVEL_10','Veterano','Alcanza el nivel 10.'),
(4,'QUEST_MASTER','Maestro de misiones','Completa 5 misiones.'),
(5,'BOSS_SLAYER','Cazador de jefes','Derrota a un jefe.');

INSERT INTO user_achievements (user_id,achievement_id) VALUES (2,1),(2,2),(3,1),(4,1);

INSERT INTO save_games (character_id,slot,play_time_s,save_data) VALUES
(1,1,5400,'{"map":"bosque.tscn","x":320,"y":208,"flags":{"intro_done":true,"met_elder":true}}'),
(4,1,9800,'{"map":"cuevas.tscn","x":128,"y":96,"flags":{"intro_done":true,"crystal_found":2}}');

-- Combates de ejemplo (el trigger concede exp y oro en las victorias)
INSERT INTO battles (character_id,enemy_id,location_id,result,turns,exp_gained,gold_gained) VALUES
(1,1,2,'victory',3,15,8),
(1,2,2,'victory',4,28,14),
(2,1,2,'victory',2,15,8),
(4,4,3,'victory',5,45,30),
(4,5,3,'defeat',9,0,0),
(3,2,2,'fled',2,0,0),
(5,1,2,'victory',3,15,8),
(4,3,3,'victory',4,35,18);
