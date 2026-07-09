CREATE TYPE modality AS ENUM (
    'MEN',
    'WOMEN'
);

CREATE TYPE team_type AS ENUM (
    'CLUB',
    'NATIONAL_TEAM'
);

CREATE TYPE player_position AS ENUM (
    'SETTER',
    'OPPOSITE',
    'OUTSIDE_HITTER',
    'MIDDLE_BLOCKER',
    'LIBERO'
);

CREATE TABLE IF NOT EXISTS competition (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    category VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS championship (
    id BIGSERIAL PRIMARY KEY,
    competition_id BIGINT NOT NULL REFERENCES competition(id),
    edition VARCHAR(255) NOT NULL,
    modality modality NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS team (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    team_type team_type NOT NULL
);

CREATE TABLE IF NOT EXISTS player (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    nationality VARCHAR(255),
    height INTEGER
);

CREATE TABLE IF NOT EXISTS award_type (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS team_participation (
    id BIGSERIAL PRIMARY KEY,
    championship_id BIGINT NOT NULL REFERENCES championship(id),
    team_id BIGINT NOT NULL REFERENCES team(id),

    CONSTRAINT uk_team_participation
        UNIQUE (championship_id, team_id)
);

CREATE TABLE IF NOT EXISTS player_participation (
    id BIGSERIAL PRIMARY KEY,
    player_id BIGINT NOT NULL REFERENCES player(id),
    team_id BIGINT NOT NULL REFERENCES team(id),
    championship_id BIGINT NOT NULL REFERENCES championship(id),
    position player_position NOT NULL,

    CONSTRAINT uk_player_participation
        UNIQUE (player_id, team_id, championship_id)
);

CREATE TABLE IF NOT EXISTS phase (
    id BIGSERIAL PRIMARY KEY,
    championship_id BIGINT NOT NULL REFERENCES championship(id),
    name VARCHAR(255) NOT NULL,
    phase_order INTEGER NOT NULL,

    CONSTRAINT uk_phase
        UNIQUE (championship_id, phase_order)
);

CREATE TABLE IF NOT EXISTS match (
    id BIGSERIAL PRIMARY KEY,
    phase_id BIGINT NOT NULL REFERENCES phase(id),
    team_a_id BIGINT NOT NULL REFERENCES team(id),
    team_b_id BIGINT NOT NULL REFERENCES team(id),
    match_date TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS match_set (
    id BIGSERIAL PRIMARY KEY,
    match_id BIGINT NOT NULL REFERENCES match(id),
    number INTEGER NOT NULL,

    CONSTRAINT uk_match_set
        UNIQUE (match_id, number)
);

CREATE TABLE IF NOT EXISTS match_set_score (
    id BIGSERIAL PRIMARY KEY,
    match_set_id BIGINT NOT NULL REFERENCES match_set(id),
    team_id BIGINT NOT NULL REFERENCES team(id),
    points INTEGER NOT NULL,

    CONSTRAINT uk_match_set_score
        UNIQUE (match_set_id, team_id)
);

CREATE TABLE IF NOT EXISTS player_match_statistic (
    id BIGSERIAL PRIMARY KEY,
    player_id BIGINT NOT NULL REFERENCES player(id),
    match_id BIGINT NOT NULL REFERENCES match(id),
    points INTEGER NOT NULL,
    attack_points INTEGER NOT NULL,
    block_points INTEGER NOT NULL,
    ace_points INTEGER NOT NULL,

    CONSTRAINT uk_player_match_statistic
        UNIQUE (player_id, match_id)
);

CREATE TABLE IF NOT EXISTS award (
    id BIGSERIAL PRIMARY KEY,
    award_type_id BIGINT NOT NULL REFERENCES award_type(id),
    player_id BIGINT NOT NULL REFERENCES player(id),
    match_id BIGINT REFERENCES match(id),
    championship_id BIGINT REFERENCES championship(id)
);