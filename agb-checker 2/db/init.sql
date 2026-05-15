-- db/init.sql
-- Consolidated Initialization Script for the German AGB Analyzer.
--
-- Two layers:
--   1. Relational facts (statute_references) — authoritative legal text.
--   2. Vector playbook (playbook) — curated unfair-clause patterns with embeddings.
--
-- Run order:
--   psql -U postgres -d agb_analyzer -f db/init.sql
--   psql -U postgres -d agb_analyzer -f db/seed_playbook.sql
--   python scripts/seed_vectors.py

-- 1. EXTENSIONS
CREATE EXTENSION IF NOT EXISTS vector;

-- 2. LAYER 1: STATUTE REFERENCES (exact legal text)
-- clause_type values must match those produced by the playbook / LLM.
CREATE TABLE IF NOT EXISTS statute_references (
    id SERIAL PRIMARY KEY,
    clause_type TEXT NOT NULL,
    paragraph TEXT NOT NULL,
    text_excerpt TEXT NOT NULL,
    official_url TEXT,
    UNIQUE (clause_type, paragraph)
);

-- 3. LAYER 2: VECTOR PLAYBOOK (curated unfair-clause patterns)
CREATE TABLE IF NOT EXISTS playbook (
    id TEXT PRIMARY KEY,                              -- e.g. 'PB-001'
    clause_type TEXT NOT NULL,
    risk_level TEXT CHECK (risk_level IN ('high', 'medium', 'low')),
    pattern_description TEXT NOT NULL,
    example_risky_wording TEXT,
    legal_reasoning TEXT NOT NULL,
    recommended_redline TEXT,
    statute_ref TEXT,
    source_url TEXT,
    source_type TEXT CHECK (source_type IN ('statute', 'case', 'agency', 'template', 'custom')),
    embedding vector(1536)                            -- OpenAI text-embedding-3-small
);

-- 4. SESSION STORE (transient analysis results — optional)
CREATE TABLE IF NOT EXISTS sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    created_at TIMESTAMPTZ DEFAULT now(),
    agb_json JSONB,
    risk_flags JSONB,
    is_active BOOLEAN DEFAULT true
);

-- 5. STATUTE REFERENCES SEED — German AGB-Recht (BGB §§ 305-310, etc.)
INSERT INTO statute_references (clause_type, paragraph, text_excerpt, official_url)
VALUES
    (
        'liability_limitation',
        '§309 Nr. 7 BGB',
        'In Allgemeinen Geschäftsbedingungen ist unwirksam ein Ausschluss oder eine Begrenzung der Haftung für Schäden aus der Verletzung des Lebens, des Körpers oder der Gesundheit, die auf einer fahrlässigen Pflichtverletzung beruhen, sowie für sonstige Schäden, die auf einer grob fahrlässigen Pflichtverletzung beruhen.',
        'https://www.gesetze-im-internet.de/bgb/__309.html'
    ),
    (
        'unilateral_change',
        '§308 Nr. 4 BGB',
        'In Allgemeinen Geschäftsbedingungen ist unwirksam die Vereinbarung eines Rechts des Verwenders, die versprochene Leistung zu ändern oder von ihr abzuweichen, wenn nicht die Vereinbarung der Änderung oder Abweichung unter Berücksichtigung der Interessen des Verwenders für den anderen Vertragsteil zumutbar ist.',
        'https://www.gesetze-im-internet.de/bgb/__308.html'
    ),
    (
        'unreasonable_disadvantage',
        '§307 Abs. 1 BGB',
        'Bestimmungen in Allgemeinen Geschäftsbedingungen sind unwirksam, wenn sie den Vertragspartner des Verwenders entgegen den Geboten von Treu und Glauben unangemessen benachteiligen. Eine unangemessene Benachteiligung kann sich auch daraus ergeben, dass die Bestimmung nicht klar und verständlich ist.',
        'https://www.gesetze-im-internet.de/bgb/__307.html'
    ),
    (
        'surprising_clause',
        '§305c BGB',
        'Bestimmungen in Allgemeinen Geschäftsbedingungen, die nach den Umständen, insbesondere nach dem äußeren Erscheinungsbild des Vertrags, so ungewöhnlich sind, dass der Vertragspartner des Verwenders mit ihnen nicht zu rechnen braucht, werden nicht Vertragsbestandteil.',
        'https://www.gesetze-im-internet.de/bgb/__305c.html'
    ),
    (
        'inclusion_requirement',
        '§305 Abs. 2 BGB',
        'Allgemeine Geschäftsbedingungen werden nur dann Bestandteil eines Vertrags, wenn der Verwender bei Vertragsschluss die andere Vertragspartei ausdrücklich darauf hinweist und ihr die Möglichkeit verschafft, in zumutbarer Weise von ihrem Inhalt Kenntnis zu nehmen.',
        'https://www.gesetze-im-internet.de/bgb/__305.html'
    ),
    (
        'withdrawal_right',
        '§355 BGB',
        'Wird einem Verbraucher durch Gesetz ein Widerrufsrecht eingeräumt, so sind er und der Unternehmer an ihre auf den Abschluss des Vertrags gerichteten Willenserklärungen nicht mehr gebunden, wenn der Verbraucher seine Willenserklärung fristgerecht widerrufen hat. Die Widerrufsfrist beträgt 14 Tage.',
        'https://www.gesetze-im-internet.de/bgb/__355.html'
    ),
    (
        'warranty_period',
        '§438 Abs. 1 Nr. 3 BGB',
        'Die Verjährungsfrist für Mängelansprüche beim Kauf beträgt zwei Jahre. Bei Verbrauchsgüterkäufen kann die Frist durch AGB nicht unter zwei Jahre, bei gebrauchten Sachen nicht unter ein Jahr verkürzt werden.',
        'https://www.gesetze-im-internet.de/bgb/__438.html'
    ),
    (
        'forum_selection',
        '§38 ZPO',
        'Eine Vereinbarung über den Gerichtsstand ist zulässig, wenn die Vertragsparteien Kaufleute, juristische Personen des öffentlichen Rechts oder öffentlich-rechtliche Sondervermögen sind. Gegenüber Verbrauchern sind solche Vereinbarungen grundsätzlich unwirksam.',
        'https://www.gesetze-im-internet.de/zpo/__38.html'
    ),
    (
        'price_change',
        '§309 Nr. 1 BGB',
        'In Allgemeinen Geschäftsbedingungen ist eine Bestimmung unwirksam, durch die der Verwender bei einer innerhalb von vier Monaten nach Vertragsschluss zu erbringenden Leistung die Erhöhung des Entgelts vorbehält. Dies gilt nicht bei Dauerschuldverhältnissen.',
        'https://www.gesetze-im-internet.de/bgb/__309.html'
    ),
    (
        'data_protection',
        'Art. 6 Abs. 1 DSGVO',
        'Die Verarbeitung personenbezogener Daten ist nur rechtmäßig, wenn mindestens eine der folgenden Bedingungen erfüllt ist: Einwilligung der betroffenen Person, Erfüllung eines Vertrags, rechtliche Verpflichtung, lebenswichtige Interessen, öffentliches Interesse oder berechtigtes Interesse. Stillschweigende Zustimmung oder Opt-Out-Modelle reichen für Newsletter und Marketing nicht aus.',
        'https://dsgvo-gesetz.de/art-6-dsgvo/'
    )
ON CONFLICT (clause_type, paragraph) DO NOTHING;
