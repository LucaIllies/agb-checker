"""PDF / text ingestion for AGB (Terms & Conditions) analysis.

Takes a PDF of an AGB document and structures it into clauses + metadata,
ready for the per-clause analyzer.
"""
import pdfplumber
import os
from openai import AsyncOpenAI
from pydantic import BaseModel
from typing import List, Optional


class AGBExtraction(BaseModel):
    """Structured fields the analyzer needs from an AGB document."""
    business_type: str           # "B2C" | "B2B" | "mixed"
    sector: str                  # "e-commerce" | "SaaS" | "service" | "other"
    company_name: Optional[str]
    country: str                 # "DE" | "AT" | "CH"
    clauses: List[str]           # verbatim list of all AGB clauses found


client = AsyncOpenAI(api_key=os.getenv("OPENAI_API_KEY"))


async def process_agb(file_path: str) -> AGBExtraction:
    """Extract structured AGB data from a PDF file."""
    text = ""
    with pdfplumber.open(file_path) as pdf:
        for page in pdf.pages:
            page_text = page.extract_text()
            if page_text:
                text += page_text + "\n"

    text = text.strip()
    if not text:
        raise ValueError(
            "Could not extract text from PDF — scanned documents are not supported yet."
        )

    system_prompt = """You are an expert legal AI assistant specialized in German AGB (Allgemeine Geschäftsbedingungen).
Your task is to extract structured data from the provided terms & conditions text according to the schema.

Strict Extraction Rules:
- clauses: Split the AGB into individual clauses. Extract every clause-level provision VERBATIM (do not paraphrase). Keep the original wording. This is critical for downstream vector search.
- business_type: "B2C" if the AGB targets consumers (Verbraucher), "B2B" if it targets businesses (Unternehmer), "mixed" if both.
- sector: Infer the business sector from context: "e-commerce", "SaaS", "service" (Dienstleistung), or "other".
- company_name: Extract the using-company name if mentioned (often appears in section 1 or imprint). Null if unclear.
- country: "DE", "AT", or "CH" based on jurisdiction clauses or language hints. Default to "DE" if unclear.
"""

    response = await client.beta.chat.completions.parse(
        model="gpt-4o-mini",
        messages=[
            {"role": "system", "content": system_prompt},
            {
                "role": "user",
                "content": (
                    "Please extract the AGB structure from the following text. "
                    "IMPORTANT: You must extract all clause-level provisions VERBATIM "
                    "(not paraphrased) so that downstream vector search over the "
                    "playbook works correctly.\n\n" + text
                ),
            },
        ],
        response_format=AGBExtraction,
    )
    return response.choices[0].message.parsed
