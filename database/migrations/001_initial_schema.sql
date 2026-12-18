-- Sacred Scroll: Initial PostgreSQL Schema
-- Respects the distinct structures of Bhagavad Gita (Adhyaya/Shloka)
-- and Sri Guru Granth Sahib Ji (Ang/Raag/Shabad/Pankti).

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Users & Profiles
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255),
    auth_provider VARCHAR(50) NOT NULL DEFAULT 'email',
    provider_user_id VARCHAR(255),
    is_email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    role VARCHAR(50) NOT NULL DEFAULT 'user',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE user_profiles (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    display_name VARCHAR(120),
    preferred_scripture VARCHAR(32) DEFAULT 'both',
    preferred_language VARCHAR(16) DEFAULT 'en',
    daily_goal_minutes INTEGER NOT NULL DEFAULT 10,
    avatar_url TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE user_preferences (
    user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    theme_mode VARCHAR(16) NOT NULL DEFAULT 'system',
    font_scale NUMERIC(3,2) NOT NULL DEFAULT 1.00,
    show_transliteration BOOLEAN NOT NULL DEFAULT TRUE,
    show_translation BOOLEAN NOT NULL DEFAULT TRUE,
    auto_scroll_speed NUMERIC(3,2) NOT NULL DEFAULT 1.00,
    notifications_enabled BOOLEAN NOT NULL DEFAULT TRUE,
    daily_reminder_time TIME,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Scriptures & Sources
CREATE TABLE scriptures (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    slug VARCHAR(64) UNIQUE NOT NULL, -- 'bhagavad_gita', 'sri_guru_granth_sahib'
    name VARCHAR(255) NOT NULL,
    native_name VARCHAR(255) NOT NULL,
    tradition VARCHAR(64) NOT NULL,
    structure_type VARCHAR(64) NOT NULL, -- 'adhyaya_shloka' | 'ang_raag_shabad_pankti'
    description TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE scripture_languages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(16) UNIQUE NOT NULL, -- 'sa', 'pa', 'en', 'hi', 'bn'
    name VARCHAR(100) NOT NULL,
    native_name VARCHAR(100) NOT NULL,
    script_name VARCHAR(64) NOT NULL -- 'Devanagari', 'Gurmukhi', 'Latin', etc.
);

CREATE TABLE scripture_sources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    scripture_id UUID NOT NULL REFERENCES scriptures(id) ON DELETE CASCADE,
    title VARCHAR(255) NOT NULL,
    author_or_translator VARCHAR(255),
    publisher VARCHAR(255),
    license_type VARCHAR(100) NOT NULL,
    attribution_text TEXT NOT NULL,
    source_url TEXT,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE scripture_books (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    scripture_id UUID NOT NULL REFERENCES scriptures(id) ON DELETE CASCADE,
    slug VARCHAR(100) NOT NULL,
    title VARCHAR(255) NOT NULL,
    native_title VARCHAR(255),
    order_index INTEGER NOT NULL DEFAULT 0,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    UNIQUE (scripture_id, slug)
);

CREATE TABLE scripture_chapters (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    scripture_id UUID NOT NULL REFERENCES scriptures(id) ON DELETE CASCADE,
    book_id UUID REFERENCES scripture_books(id) ON DELETE SET NULL,
    chapter_number INTEGER NOT NULL, -- Adhyaya number for Gita, or Ang number for SGGS
    unit_type VARCHAR(32) NOT NULL DEFAULT 'adhyaya', -- 'adhyaya' | 'ang'
    title VARCHAR(255),
    native_title VARCHAR(255),
    summary TEXT,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    UNIQUE (scripture_id, unit_type, chapter_number)
);

CREATE TABLE scripture_passages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    scripture_id UUID NOT NULL REFERENCES scriptures(id) ON DELETE CASCADE,
    chapter_id UUID REFERENCES scripture_chapters(id) ON DELETE SET NULL,
    canonical_ref VARCHAR(120) NOT NULL, -- e.g. 'BG 2.47' or 'SGGS Ang 1 Shabad 1'
    passage_type VARCHAR(32) NOT NULL, -- 'shloka' | 'shabad'
    order_index INTEGER NOT NULL,
    -- Gita-specific
    adhyaya_number INTEGER,
    shloka_number INTEGER,
    -- Gurbani-specific
    ang_number INTEGER,
    raag_name VARCHAR(120),
    shabad_number INTEGER,
    mahalla VARCHAR(64),
    -- Common
    original_text TEXT NOT NULL,
    search_vector TSVECTOR,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (scripture_id, canonical_ref)
);

CREATE INDEX idx_passages_scripture_order ON scripture_passages(scripture_id, order_index);
CREATE INDEX idx_passages_gita_ref ON scripture_passages(scripture_id, adhyaya_number, shloka_number);
CREATE INDEX idx_passages_gurbani_ref ON scripture_passages(scripture_id, ang_number, shabad_number);
CREATE INDEX idx_passages_search ON scripture_passages USING GIN(search_vector);

CREATE TABLE scripture_lines (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    line_number INTEGER NOT NULL, -- Pankti number or Pada number
    original_text TEXT NOT NULL,
    metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
    UNIQUE (passage_id, line_number)
);

CREATE TABLE translations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    line_id UUID REFERENCES scripture_lines(id) ON DELETE CASCADE,
    language_code VARCHAR(16) NOT NULL REFERENCES scripture_languages(code),
    source_id UUID REFERENCES scripture_sources(id) ON DELETE SET NULL,
    translated_text TEXT NOT NULL,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE transliterations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    line_id UUID REFERENCES scripture_lines(id) ON DELETE CASCADE,
    script_scheme VARCHAR(64) NOT NULL DEFAULT 'IAST',
    transliteration_text TEXT NOT NULL,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE commentaries (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    language_code VARCHAR(16) NOT NULL REFERENCES scripture_languages(code),
    source_id UUID REFERENCES scripture_sources(id) ON DELETE SET NULL,
    commentary_text TEXT NOT NULL,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE language_words (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    word_order INTEGER NOT NULL,
    original_word VARCHAR(255) NOT NULL,
    transliteration VARCHAR(255),
    grammatical_info VARCHAR(255),
    contextual_meaning TEXT NOT NULL,
    language_code VARCHAR(16) NOT NULL DEFAULT 'en',
    is_verified BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE cross_references (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    source_passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    target_passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    relationship_type VARCHAR(64) NOT NULL DEFAULT 'thematic',
    notes TEXT,
    CHECK (source_passage_id <> target_passage_id)
);

-- 3. AI Studies & Discovery
CREATE TABLE ai_studies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    study_type VARCHAR(64) NOT NULL, -- 'explain_simply', 'deeper_study', 'original_language', 'apply_daily_life'
    language_code VARCHAR(16) NOT NULL DEFAULT 'en',
    prompt_version VARCHAR(32) NOT NULL,
    response_payload JSONB NOT NULL,
    is_reviewed BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE discover_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    scripture_id UUID REFERENCES scriptures(id) ON DELETE SET NULL,
    passage_id UUID REFERENCES scripture_passages(id) ON DELETE SET NULL,
    category VARCHAR(64) NOT NULL,
    difficulty_level VARCHAR(32) NOT NULL DEFAULT 'beginner',
    language_code VARCHAR(16) NOT NULL DEFAULT 'en',
    title VARCHAR(255) NOT NULL,
    summary TEXT NOT NULL,
    body TEXT NOT NULL,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE daily_wisdom (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    wisdom_date DATE NOT NULL,
    scripture_id UUID NOT NULL REFERENCES scriptures(id) ON DELETE CASCADE,
    passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    language_code VARCHAR(16) NOT NULL DEFAULT 'en',
    simple_explanation TEXT NOT NULL,
    reflection TEXT NOT NULL,
    practical_application TEXT NOT NULL,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,
    UNIQUE (wisdom_date, scripture_id, language_code)
);

-- 4. Reading Plans & User Progress
CREATE TABLE reading_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    scripture_id UUID REFERENCES scriptures(id) ON DELETE SET NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    duration_days INTEGER NOT NULL,
    is_premium BOOLEAN NOT NULL DEFAULT FALSE,
    is_published BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE reading_plan_days (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    plan_id UUID NOT NULL REFERENCES reading_plans(id) ON DELETE CASCADE,
    day_number INTEGER NOT NULL,
    title VARCHAR(255) NOT NULL,
    passage_ids UUID[] NOT NULL DEFAULT '{}',
    reflection_prompt TEXT,
    UNIQUE (plan_id, day_number)
);

CREATE TABLE user_reading_plans (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    plan_id UUID NOT NULL REFERENCES reading_plans(id) ON DELETE CASCADE,
    current_day INTEGER NOT NULL DEFAULT 1,
    status VARCHAR(32) NOT NULL DEFAULT 'active',
    started_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ,
    UNIQUE (user_id, plan_id)
);

CREATE TABLE reading_progress (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    scripture_id UUID NOT NULL REFERENCES scriptures(id) ON DELETE CASCADE,
    passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    last_read_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, scripture_id)
);

-- 5. Personal Library
CREATE TABLE bookmarks (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    language_code VARCHAR(16) NOT NULL DEFAULT 'en',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, passage_id)
);

CREATE TABLE user_notes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    passage_id UUID NOT NULL REFERENCES scripture_passages(id) ON DELETE CASCADE,
    note_text TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE saved_studies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    ai_study_id UUID NOT NULL REFERENCES ai_studies(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, ai_study_id)
);

CREATE TABLE search_history (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    query_text VARCHAR(255) NOT NULL,
    scripture_filter VARCHAR(64),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Subscriptions, Notifications & Admin
CREATE TABLE subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    provider VARCHAR(32) NOT NULL, -- 'google_play' | 'apple_app_store' | 'revenuecat'
    product_id VARCHAR(120) NOT NULL,
    status VARCHAR(32) NOT NULL, -- 'active' | 'expired' | 'cancelled' | 'grace_period'
    expires_at TIMESTAMPTZ,
    raw_receipt JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    notification_type VARCHAR(64) NOT NULL,
    title VARCHAR(255) NOT NULL,
    body TEXT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    sent_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE admin_users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    admin_role VARCHAR(64) NOT NULL, -- 'super_admin' | 'content_editor' | 'sanskrit_reviewer' | 'gurbani_reviewer' | 'ai_reviewer' | 'support_admin'
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE editorial_reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    entity_type VARCHAR(64) NOT NULL,
    entity_id UUID NOT NULL,
    reviewer_id UUID REFERENCES admin_users(id) ON DELETE SET NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'pending', -- 'pending' | 'approved' | 'rejected'
    review_notes TEXT,
    reviewed_at TIMESTAMPTZ
);

CREATE TABLE content_audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    actor_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    action VARCHAR(64) NOT NULL,
    entity_type VARCHAR(64) NOT NULL,
    entity_id UUID NOT NULL,
    changes JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
