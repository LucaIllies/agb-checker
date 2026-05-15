# AGB Analyzer — German Terms & Conditions Checker

AI-powered analysis of German AGB (Allgemeine Geschäftsbedingungen) against
BGB §§ 305-310 and consumer-protection law. Upload a PDF, receive a
structured risk report with per-clause findings, statute citations, and
ready-to-paste German redlines.

Built as the **Applied AI capstone** at Nova School of Business and Economics.

## Why this project

German AGB are notoriously full of clauses that are technically void under
§§ 305-310 BGB but that consumers and small business owners never know to
challenge. A Fachanwalt review costs €300-600/h — not viable for routine
contract checks. AGB Analyzer is the **AI Unit Economics** of legal-review
applied to AGB: structured Pydantic outputs, RAG-grounded against a curated
playbook of 17 unfair-clause patterns, deterministic statute lookups, and
~€0.013 inference cost per analysis.

## The architecture in one paragraph

PDF → text extraction (pdfplumber) → GPT-4o-mini structures each clause into
a typed Pydantic object → per-clause vector search (pgvector + cosine
similarity over 1,536-dim embeddings) retrieves the top-3 matching
unfair-clause patterns from our curated playbook → SQL lookup of the
relevant BGB / DSGVO statute text → GPT-4o-mini synthesizes the final
Finding (risk level, plain-language reasoning, German redline, statute
citation). **The LLM never invents legal text** — every statute reference
and every redline base pattern comes from the database. This is RAG used
exactly as the Applied AI assignment defines it: "Mitigation = RAG to
ground the AI in facts."

## Stack

- **Frontend:** Streamlit (`UX/UX.py`)
- **Backend:** FastAPI (`app/main.py`), async via uvicorn
- **Database:** PostgreSQL 15 + pgvector extension
- **AI:** OpenAI API — GPT-4o-mini for extraction & synthesis,
  `text-embedding-3-small` (1,536-dim) for vector matching
- **PDF parsing:** pdfplumber

## Setup

### 1. Install PostgreSQL + pgvector

```bash
# macOS
brew install postgresql pgvector
brew services start postgresql

# Linux: apt-get install postgresql postgresql-contrib + build pgvector from source
```

### 2. Provision the database

```sql
CREATE USER postgres WITH PASSWORD 'password' SUPERUSER;
CREATE DATABASE agb_analyzer OWNER postgres;
```

### 3. Load the schema and seed data

```bash
psql -U postgres -d agb_analyzer -f db/init.sql
psql -U postgres -d agb_analyzer -f db/seed_playbook.sql
```

### 4. Install Python dependencies

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### 5. Configure environment

```bash
cp .env.example .env
# Edit .env: set OPENAI_API_KEY and DATABASE_URL
```

### 6. Compute embeddings for the playbook

```bash
python scripts/seed_vectors.py
```

This embeds each of the 17 playbook entries with OpenAI's
`text-embedding-3-small` and stores the 1,536-dim vector back into the
`playbook.embedding` column. Idempotent: re-running only re-embeds rows
that changed.

### 7. Start the API

```bash
uvicorn app.main:app --reload
```

The FastAPI server runs on `http://localhost:8000`.

### 8. Start the Streamlit UI

In a separate terminal:

```bash
streamlit run UX/UX.py
```

The UI runs on `http://localhost:8501` and posts uploads to the API.

## API

### `GET /health`

Quick check that the API is up and the database is reachable.

### `POST /analyze`

Multipart upload of a PDF. Returns the structured `AnalysisReport`:

```json
{
  "profile": "Sample Online-Shop GmbH · B2C · e-commerce (DE)",
  "date": "2026-05-14",
  "summary": {"high": 3, "medium": 2, "low": 1, "total": 6},
  "findings": [
    {
      "risk": "high",
      "title": "Vollständiger Haftungsausschluss verstößt gegen §309 Nr. 7 BGB",
      "clause": "Der Anbieter haftet nicht für Schäden ...",
      "body": "...",
      "redline": "Die Haftung des Anbieters für Vorsatz und grobe Fahrlässigkeit ...",
      "statute": "§309 Nr. 7 BGB",
      "source": "Playbook PB-001"
    }
  ],
  "brief": "Profile: ...\nDate: ...\n\nPriority actions:\n  ..."
}
```

## Extending the playbook

The playbook lives in `db/seed_playbook.sql`. Each entry has:

- `id` (e.g. `PB-018`)
- `clause_type` — must match a `clause_type` in `statute_references` for
  the statute lookup to find the right paragraph
- `risk_level` — `high`, `medium`, or `low`
- `pattern_description` — short English description of the risky pattern
- `example_risky_wording` — example German clause text (used for the
  semantic match)
- `legal_reasoning` — why the clause is risky, with statute citation
- `recommended_redline` — a concrete German replacement clause
- `statute_ref` — short reference string
- `source_url`, `source_type` — provenance metadata

After adding entries, re-run:

```bash
psql -U postgres -d agb_analyzer -f db/seed_playbook.sql
python scripts/seed_vectors.py
```

The `ON CONFLICT (id) DO UPDATE` clause resets `embedding` to NULL for
changed rows, so `seed_vectors.py` re-embeds them on the next run.

## Risk & mitigation (assignment criterion)

- **Hallucination risk:** generic LLMs invent BGB paragraph numbers,
  case-law citations, and rate figures.
  **Mitigation:** RAG. Every statute paragraph and every redline base
  pattern is retrieved from a curated database, never generated. The
  LLM only synthesizes language, never legal facts. If no playbook
  pattern passes the similarity threshold (0.25), the system is forced
  to return `risk=low, title="Within standard scope"`.

- **Data privacy:** uploaded PDFs are processed in-memory and discarded
  at session end. No long-term storage of contract content.

- **Escalation:** explicit disclaimer in every brief — "not legal
  advice; not a substitute for a Fachanwalt." Decision-support, not
  decision-maker.

## License

MIT for the code structure. The playbook content is curated for
educational purposes; not legal advice.

## Acknowledgements

Architecture pattern adapted from the *Veritas* freelancer contract
analyzer (Nova SBE Advanced ML T4 2025/26) — same RAG-grounded
clause-by-clause analysis stack, retargeted from freelance contracts
to AGB.
