CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(32) NOT NULL DEFAULT 'USER',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE user_profiles (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    display_name VARCHAR(120) NOT NULL,
    jlpt_target VARCHAR(10) NOT NULL DEFAULT 'N4',
    residence_status VARCHAR(64),
    default_lat DOUBLE PRECISION DEFAULT 35.6812,
    default_lng DOUBLE PRECISION DEFAULT 139.7671,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE user_preferences (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    ui_language VARCHAR(8) NOT NULL DEFAULT 'en',
    source_language VARCHAR(8) NOT NULL DEFAULT 'ja',
    target_language VARCHAR(8) NOT NULL DEFAULT 'en',
    theme VARCHAR(16) NOT NULL DEFAULT 'light',
    gps_consent BOOLEAN NOT NULL DEFAULT FALSE,
    mic_consent BOOLEAN NOT NULL DEFAULT FALSE,
    camera_consent BOOLEAN NOT NULL DEFAULT FALSE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE dictionary_entries (
    id BIGSERIAL PRIMARY KEY,
    headword_kanji VARCHAR(128),
    reading_kana VARCHAR(128) NOT NULL,
    romaji VARCHAR(160) NOT NULL,
    part_of_speech VARCHAR(128) NOT NULL,
    jlpt_level VARCHAR(8),
    english_meanings TEXT[] NOT NULL,
    burmese_meanings TEXT[] NOT NULL,
    is_verified_source BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE kanji_entries (
    character_glyph VARCHAR(8) PRIMARY KEY,
    stroke_count SMALLINT,
    onyomi TEXT[] NOT NULL DEFAULT '{}',
    kunyomi TEXT[] NOT NULL DEFAULT '{}',
    english_meanings TEXT[] NOT NULL DEFAULT '{}',
    burmese_meanings TEXT[] NOT NULL DEFAULT '{}',
    jlpt_level VARCHAR(8)
);

CREATE TABLE vocabulary_collections (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(120) NOT NULL,
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE vocabulary_collection_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    collection_id UUID NOT NULL REFERENCES vocabulary_collections(id) ON DELETE CASCADE,
    dictionary_entry_id BIGINT REFERENCES dictionary_entries(id) ON DELETE SET NULL,
    custom_term VARCHAR(160) NOT NULL,
    reading_kana VARCHAR(160),
    meaning_en TEXT,
    meaning_my TEXT,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (collection_id, custom_term)
);

CREATE TABLE vocabulary_favorites (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    dictionary_entry_id BIGINT NOT NULL REFERENCES dictionary_entries(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, dictionary_entry_id)
);

CREATE TABLE search_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    query_text TEXT NOT NULL,
    query_lang VARCHAR(16),
    result_count INT NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE translation_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    source_lang VARCHAR(16) NOT NULL,
    target_lang VARCHAR(16) NOT NULL,
    source_text TEXT NOT NULL,
    translated_text TEXT NOT NULL,
    engine_used VARCHAR(64) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE scanned_images (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    scene_category VARCHAR(64),
    extracted_text TEXT NOT NULL,
    corrected_text TEXT,
    translation_en TEXT,
    translation_my TEXT,
    confidence_score DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE speech_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    mode VARCHAR(32) NOT NULL,
    source_lang VARCHAR(16) NOT NULL,
    target_lang VARCHAR(16) NOT NULL,
    transcript_text TEXT NOT NULL,
    translated_text TEXT NOT NULL,
    duration_seconds DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE conversation_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    mode VARCHAR(32) NOT NULL,
    scenario VARCHAR(80) NOT NULL,
    proficiency_level VARCHAR(24),
    started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ended_at TIMESTAMPTZ
);

CREATE TABLE conversation_messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    session_id UUID NOT NULL REFERENCES conversation_sessions(id) ON DELETE CASCADE,
    sender VARCHAR(16) NOT NULL,
    content_text TEXT NOT NULL,
    feedback_json JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE learning_goals (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    daily_target_words INT NOT NULL DEFAULT 10,
    daily_target_minutes INT NOT NULL DEFAULT 20,
    active_from DATE NOT NULL DEFAULT CURRENT_DATE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE learning_progress (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    progress_date DATE NOT NULL,
    words_studied INT NOT NULL DEFAULT 0,
    study_minutes INT NOT NULL DEFAULT 0,
    streak_days INT NOT NULL DEFAULT 0,
    UNIQUE (user_id, progress_date)
);

CREATE TABLE jlpt_progress (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    level VARCHAR(8) NOT NULL,
    mastered_vocab_count INT NOT NULL DEFAULT 0,
    total_vocab_target INT NOT NULL DEFAULT 100,
    mastered_kanji_count INT NOT NULL DEFAULT 0,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, level)
);

CREATE TABLE saved_locations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name_en VARCHAR(200) NOT NULL,
    name_ja VARCHAR(200),
    category VARCHAR(64) NOT NULL,
    address TEXT,
    lat DOUBLE PRECISION NOT NULL,
    lng DOUBLE PRECISION NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE navigation_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    origin_lat DOUBLE PRECISION NOT NULL,
    origin_lng DOUBLE PRECISION NOT NULL,
    dest_lat DOUBLE PRECISION NOT NULL,
    dest_lng DOUBLE PRECISION NOT NULL,
    destination_name VARCHAR(200) NOT NULL,
    category VARCHAR(64),
    distance_meters DOUBLE PRECISION,
    walking_seconds INT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE intent_predictions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    model_name VARCHAR(64) NOT NULL,
    predicted_intent VARCHAR(64) NOT NULL,
    confidence DOUBLE PRECISION NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE analytics_events (
    id BIGSERIAL PRIMARY KEY,
    event_type VARCHAR(64) NOT NULL,
    category_or_dir VARCHAR(64),
    metadata JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
