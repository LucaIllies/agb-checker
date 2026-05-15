"""Clause-by-clause AGB risk analysis — the orchestration brain.

For each extracted AGB clause this module:
  1. Runs vector search over the playbook (Layer 2)
  2. Pulls matching statute references (Layer 1)
  3. Asks an LLM to synthesize a single Finding (risk level, plain-
     language body, suggested redline, statute citation)

No rate-benchmark logic — AGB analysis is purely about clause validity
under BGB §§ 305-310 and related consumer-protection statutes.
"""
import os
from typing import List, Optional

from openai import AsyncOpenAI
from pydantic import BaseModel
from sqlalchemy.ext.asyncio import AsyncSession

from app.services.ingestion import AGBExtraction
from db import playbook_lookup, statute_lookup

_LLM_MODEL = "gpt-4o-mini"
_client = AsyncOpenAI(api_key=os.getenv("OPENAI_API_KEY"))


class Finding(BaseModel):
    risk: str  # "high" | "medium" | "low"
    title: str
    clause: str
    body: str
    redline: Optional[str] = None
    statute: Optional[str] = None
    source: str


_SYSTEM_PROMPT = """You are a German contract-law expert analyzing AGB (Allgemeine Geschäftsbedingungen — terms & conditions).

You will receive:
  1. A specific clause from a German AGB.
  2. Up to 3 candidate playbook entries (patterns of known unfair/invalid AGB clauses, with legal reasoning and redlines).
  3. Optional statutory references (BGB §§ 305-310, UWG, Fernabsatzgesetz, DSGVO, etc.).
  4. Information about the AGB's audience (B2C vs B2B) — this affects validity, since B2C is more strictly protected.

Output ONE Finding. Classify risk as follows:
  - "high"   — clause is presumptively unwirksam (void) under §§ 305c, 307, 308, or 309 BGB, or violates consumer protection law.
  - "medium" — clause is legally valid but borderline / unfavorable to the counter-party / departs from industry standards.
  - "low"    — clause is within standard scope; no action required.

Rules:
  - If none of the playbook candidates are a real match, return risk="low", title="Within standard scope".
  - Quote the clause verbatim in the "clause" field; do not paraphrase it.
  - The "body" must be 2-3 sentences in English, citing the statute (§-number) or BGH case law where applicable.
  - "redline" must be a concrete replacement sentence in the same language as the original clause (German -> German), or null.
  - "source" must cite either the matched playbook entry (e.g. "Playbook PB-001"), the statute (e.g. "§309 Nr. 7 BGB"), or "Statutory default".
"""


async def _analyze_single_clause(
    clause: str,
    playbook_matches: List[playbook_lookup.PlaybookMatch],
    statutes: List[statute_lookup.StatuteRef],
    audience_context: Optional[str],
) -> Finding:
    pb_context = "\n".join(
        f"[{m.id}] {m.clause_type} (risk={m.risk_level}, similarity={m.similarity:.2f})\n"
        f"  Pattern: {m.pattern_description}\n"
        f"  Reasoning: {m.legal_reasoning}\n"
        f"  Suggested redline: {m.recommended_redline or '-'}\n"
        f"  Statute: {m.statute_ref or '-'}"
        for m in playbook_matches
    ) or "(no playbook matches above similarity floor)"

    stat_context = "\n".join(
        f"{s.paragraph}: {s.text_excerpt}" for s in statutes
    ) or "(none)"

    user_msg = (
        f"CLAUSE:\n{clause}\n\n"
        f"PLAYBOOK CANDIDATES:\n{pb_context}\n\n"
        f"STATUTE REFERENCES:\n{stat_context}\n\n"
        f"AUDIENCE CONTEXT:\n{audience_context or '(not specified)'}\n"
    )

    resp = await _client.beta.chat.completions.parse(
        model=_LLM_MODEL,
        messages=[
            {"role": "system", "content": _SYSTEM_PROMPT},
            {"role": "user", "content": user_msg},
        ],
        response_format=Finding,
    )
    return resp.choices[0].message.parsed


def _build_audience_context(extraction: AGBExtraction) -> str:
    return (
        f"This AGB targets {extraction.business_type} customers "
        f"in the {extraction.sector} sector. "
        f"Country: {extraction.country}. "
        f"{'CONSUMER PROTECTION RULES APPLY MORE STRICTLY.' if extraction.business_type == 'B2C' else ''}"
    )


async def analyze(
    extraction: AGBExtraction,
    session: AsyncSession,
) -> List[Finding]:
    """Run the full clause analysis over an extracted AGB document."""
    findings: List[Finding] = []
    audience_context = _build_audience_context(extraction)

    for clause in extraction.clauses:
        matches = await playbook_lookup.lookup(clause, session=session, top_k=3)

        statutes: List[statute_lookup.StatuteRef] = []
        if matches:
            statutes = await statute_lookup.lookup(matches[0].clause_type, session)

        try:
            finding = await _analyze_single_clause(
                clause=clause,
                playbook_matches=matches,
                statutes=statutes,
                audience_context=audience_context,
            )
            findings.append(finding)
        except Exception as e:
            findings.append(
                Finding(
                    risk="low",
                    title="Analysis error",
                    clause=clause,
                    body=f"This clause could not be analyzed automatically ({type(e).__name__}).",
                    redline=None,
                    statute=None,
                    source="System",
                )
            )

    return findings
