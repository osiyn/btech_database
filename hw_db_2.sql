/*
Аккаунты игроков
account_id - айди игрока
email - почта игрока
password_hash - пароль будем хранить в виде хеша
created_at - время создания
last_login - последнее время входа
*/
CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_login TIMESTAMPTZ
);

/*
Расы персонажей
race_id - айди расы
race_name - название расы
base_health - базовое кол-во здоровья для данной расы
base_mana - базовое кол-во маны для данной расы
racial_ability - способности расы, просто текстом, но можно вынести в отдельную табличку
*/
CREATE TABLE races (
    race_id SERIAL PRIMARY KEY,
    race_name VARCHAR(50) NOT NULL UNIQUE,
    base_health INT NOT NULL CHECK (base_health > 0),
    base_mana INT NOT NULL CHECK (base_mana >= 0)
);

/*
Способности рас
race_id - привязка к расе
ability_name - название способности
ability_description - описание способности
cooldown_seconds - время восстановления способности
*/
CREATE TABLE racial_abilities (
    race_id INT NOT NULL,
    ability_name VARCHAR(50) NOT NULL,
    ability_description TEXT NOT NULL,
    cooldown_seconds INT CHECK (cooldown_seconds >= 0),
    is_passive BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (race_id, ability_name),
    FOREIGN KEY (race_id) REFERENCES races(race_id) ON DELETE CASCADE
);

/*
Классы персонажей
class_id - айди класса
class_name - название класса
primary_stat - основные статы для данного класса
armor_type - тип брони которые доступны данному классу
*/
CREATE TABLE classes (
    class_id SERIAL PRIMARY KEY,
    class_name VARCHAR(50) NOT NULL UNIQUE,
    primary_stat VARCHAR(20) NOT NULL CHECK (primary_stat IN ('strength', 'agility', 'intelligence', 'wisdom')),
    armor_type VARCHAR(20) NOT NULL CHECK (armor_type IN ('cloth', 'leather', 'mail', 'plate'))
);

/*
Персонажи, которые создают игроки
character_id - айди персонажа
account_id - аккаунт игрока к которому привязан персонаж
race_id - к какой расе относится персонаж
class_id - к какому классу относится персонаж
level - уровень персонажа
name - имя персонажа
health - уровень здоровья
mana - уровень манны
experience - уровень опыта
gold - кол-во золота на персонаже
created_at - время создания
last_played - последнее время захода за персонажа
*/
CREATE TABLE characters (
    character_id SERIAL PRIMARY KEY,
    account_id INT NOT NULL,
    race_id INT NOT NULL,
    class_id INT NOT NULL,
    level INT NOT NULL DEFAULT 1,
    name VARCHAR(50) NOT NULL UNIQUE,
    health INT NOT NULL CHECK (health > 0),
    mana INT NOT NULL CHECK (mana >= 0),
    experience BIGINT NOT NULL DEFAULT 0 CHECK (experience >= 0),
    gold INT NOT NULL DEFAULT 0 CHECK (gold >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_played TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    FOREIGN KEY (account_id) REFERENCES accounts(account_id) ON DELETE CASCADE,
    FOREIGN KEY (race_id) REFERENCES races(race_id) ON DELETE RESTRICT,
    FOREIGN KEY (class_id) REFERENCES classes(class_id) ON DELETE RESTRICT
);

/*
Типы доступных предметов
item_type_id - айди типа предмета
type_name - название типа предмета
description - описание
*/
CREATE TABLE item_types (
    item_type_id SERIAL PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

/*
Предметы
item_id - айди предмета
item_type_id - привязываем предмет к конкретному типу
name - название предмета
description - описание предмета
required_level - нужный уровень для владения ношения предмета
weight - вес предмета
*/
CREATE TABLE items (
    item_id SERIAL PRIMARY KEY,
    item_type_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    required_level INT NOT NULL CHECK (required_level >= 1),
    weight INT NOT NULL CHECK (weight >= 0),
    UNIQUE (name),
    FOREIGN KEY (item_type_id) REFERENCES item_types(item_type_id) ON DELETE RESTRICT
);

/*
Инвентарь персонажа
привязывает к персонажу, распологается в слотах
character_id - айди персонажа
item_id - айди предмета
slot - номер слота
quantity - количество предметоа
is_equipped - надето на персонажа или нет
*/
CREATE TABLE character_items (
    character_id INT NOT NULL,
    item_id INT NOT NULL,
    slot INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    is_equipped BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (character_id, slot),
    FOREIGN KEY (character_id) REFERENCES characters(character_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES items(item_id) ON DELETE CASCADE
);

/*
Квесты
quest_id - айди задания
title - заголовок задания
description - описание задания
required_level - нужны уровень для прохождения задания
reward_experience - сколько получит персонаж опыта
reward_gold - сколько получит персонаж золота
repeatable - возможность перепрохождения
*/
CREATE TABLE quests (
    quest_id SERIAL PRIMARY KEY,
    title VARCHAR(100) NOT NULL UNIQUE,
    description TEXT NOT NULL,
    required_level INT NOT NULL CHECK (required_level >= 1),
    reward_experience INT NOT NULL CHECK (reward_experience >= 0),
    reward_gold INT NOT NULL CHECK (reward_gold >= 0),
    repeatable BOOLEAN NOT NULL DEFAULT FALSE
);

/*
Прогресс квестов для персонажей
character_id - айди персонада выполняющего задание
quest_id - айди задания
status - статус выполнения
accepted_at - время взятия задания
completed_at - время окончания выполнения
*/
CREATE TABLE character_quests (
    character_id INT NOT NULL,
    quest_id INT NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('available', 'in_progress', 'completed')),
    accepted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ,
    PRIMARY KEY (character_id, quest_id),
    FOREIGN KEY (character_id) REFERENCES characters(character_id) ON DELETE CASCADE,
    FOREIGN KEY (quest_id) REFERENCES quests(quest_id) ON DELETE CASCADE,
    CONSTRAINT completed_implies_timestamp CHECK (status != 'completed' OR completed_at IS NOT NULL)
);

/*
Гильдии
guild_id - айди гильдии
name - название гильдии
created_at - время создания
founder_character_id - айди создателя гильдии
*/
CREATE TABLE guilds (
    guild_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    founder_character_id INT NOT NULL,
    FOREIGN KEY (founder_character_id) REFERENCES characters(character_id) ON DELETE RESTRICT
);

/*
Члены гильдий
guild_id - айди гильдии
character_id - айди песонажа состоящего в гильдии
role - роль персонажа в гильдии
joined_at - время вступления в гильдию
*/
CREATE TABLE guild_members (
    guild_id INT NOT NULL,
    character_id INT NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('member', 'officer', 'leader')),
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (guild_id, character_id),
    UNIQUE (character_id),
    FOREIGN KEY (guild_id) REFERENCES guilds(guild_id) ON DELETE CASCADE,
    FOREIGN KEY (character_id) REFERENCES characters(character_id) ON DELETE CASCADE
);

/*
Локации мира
location_id - айди локации
name - название локации
level_range - храним в виде отрезка доступных уровней для локации
*/
CREATE TABLE locations (
    location_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    level_range INT4RANGE NOT NULL CHECK (level_range && int4range(1, 100))
);

/*
Не игровые персонажи
привязываем к локации
npc_id - айди
location_id - айди локации
name - имя
npc_type - тип персонажа
level - уровень
health - количество здоровья
*/
CREATE TABLE npcs (
    npc_id SERIAL PRIMARY KEY,
    location_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    npc_type VARCHAR(20) NOT NULL CHECK (npc_type IN ('enemy', 'vendor', 'quest_giver', 'trainer')),
    level INT NOT NULL CHECK (level BETWEEN 1 AND 100),
    health INT NOT NULL CHECK (health > 0),
    FOREIGN KEY (location_id) REFERENCES locations(location_id) ON DELETE RESTRICT
);
