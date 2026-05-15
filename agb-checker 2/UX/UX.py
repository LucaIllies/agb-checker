import os

import requests
import streamlit as st

API_URL = os.getenv("API_URL", "http://localhost:8000")

st.set_page_config(
    page_title="AGB Analyzer — German Terms & Conditions",
    page_icon=None,
    layout="centered",
    initial_sidebar_state="collapsed",
)

st.markdown(
    """
    <style>
    @import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&display=swap');

    html, body, [class*="css"] {
        font-family: 'Inter', system-ui, sans-serif;
        color: #1a1a1a;
    }
    .block-container {
        padding-top: 3rem;
        padding-bottom: 4rem;
        max-width: 780px;
    }

    .wordmark {
        font-size: 0.85rem;
        font-weight: 600;
        letter-spacing: 0.08em;
        text-transform: uppercase;
        color: #6b7280;
        margin-bottom: 0.2rem;
    }
    .page-title {
        font-size: 1.75rem;
        font-weight: 600;
        color: #111827;
        margin: 0 0 0.5rem 0;
        line-height: 1.3;
    }
    .page-sub {
        font-size: 0.9rem;
        color: #6b7280;
        margin: 0 0 2rem 0;
        line-height: 1.6;
    }

    hr.light { border: none; border-top: 1px solid #e5e7eb; margin: 1.8rem 0; }

    .section-label {
        font-size: 0.7rem;
        font-weight: 600;
        letter-spacing: 0.1em;
        text-transform: uppercase;
        color: #9ca3af;
        margin-bottom: 0.75rem;
    }

    .summary-row {
        display: flex;
        gap: 2rem;
        margin-bottom: 1.5rem;
    }
    .summary-num {
        font-size: 1.4rem;
        font-weight: 600;
        color: #111827;
        line-height: 1;
    }
    .summary-num.red    { color: #dc2626; }
    .summary-num.amber  { color: #b45309; }
    .summary-num.green  { color: #15803d; }
    .summary-desc {
        font-size: 0.78rem;
        color: #6b7280;
        margin-top: 2px;
    }

    .finding {
        border-top: 1px solid #e5e7eb;
        padding: 1.1rem 0;
    }
    .finding:last-child { border-bottom: 1px solid #e5e7eb; }

    .finding-header {
        display: flex;
        align-items: baseline;
        gap: 0.75rem;
        margin-bottom: 0.4rem;
    }
    .finding-title {
        font-size: 0.95rem;
        font-weight: 600;
        color: #111827;
    }
    .risk-tag {
        font-size: 0.68rem;
        font-weight: 600;
        letter-spacing: 0.05em;
        text-transform: uppercase;
        padding: 2px 7px;
        border-radius: 3px;
        white-space: nowrap;
    }
    .risk-high   { background: #fee2e2; color: #991b1b; }
    .risk-medium { background: #fef3c7; color: #92400e; }
    .risk-low    { background: #f0fdf4; color: #166534; }

    .clause-text {
        font-size: 0.82rem;
        color: #6b7280;
        font-style: italic;
        margin-bottom: 0.5rem;
        padding-left: 0.75rem;
        border-left: 2px solid #e5e7eb;
    }
    .finding-body {
        font-size: 0.875rem;
        color: #374151;
        line-height: 1.6;
        margin-bottom: 0.6rem;
    }

    .redline-block {
        background: #f9fafb;
        border: 1px solid #d1fae5;
        border-left: 3px solid #059669;
        border-radius: 0 4px 4px 0;
        padding: 0.55rem 0.8rem;
        font-size: 0.82rem;
        color: #065f46;
        margin-top: 0.4rem;
    }
    .redline-label {
        font-size: 0.68rem;
        font-weight: 600;
        text-transform: uppercase;
        letter-spacing: 0.06em;
        color: #059669;
        margin-bottom: 3px;
    }

    .meta-line {
        font-size: 0.75rem;
        color: #9ca3af;
        margin-top: 0.5rem;
    }
    .meta-line span { margin-right: 1.2rem; }

    .brief-box {
        background: #f9fafb;
        border: 1px solid #e5e7eb;
        border-radius: 6px;
        padding: 1.25rem 1.4rem;
        font-size: 0.875rem;
        line-height: 1.7;
        color: #374151;
    }

    .footer {
        font-size: 0.75rem;
        color: #d1d5db;
        margin-top: 3rem;
        border-top: 1px solid #f3f4f6;
        padding-top: 1rem;
    }
    </style>
    """,
    unsafe_allow_html=True,
)

DEMO_FINDINGS = [
    {
        "risk": "high",
        "title": "Vollstaendiger Haftungsausschluss verstoesst gegen §309 Nr. 7 BGB",
        "clause": "Der Anbieter haftet nicht fuer Schaeden, die dem Kunden aus der Nutzung der Dienstleistung entstehen.",
        "body": (
            "§309 Nr. 7 BGB verbietet in AGB den Haftungsausschluss bei Personenschaeden (auch "
            "bei einfacher Fahrlaessigkeit) sowie bei grob fahrlaessiger Pflichtverletzung. "
            "Die Klausel ist gegenueber Verbrauchern unwirksam."
        ),
        "redline": (
            "Die Haftung des Anbieters fuer Vorsatz und grobe Fahrlaessigkeit sowie fuer "
            "Schaeden aus der Verletzung des Lebens, des Koerpers oder der Gesundheit bleibt "
            "unberuehrt. Im Uebrigen ist die Haftung auf den typischerweise vorhersehbaren "
            "Schaden begrenzt."
        ),
        "statute": "§309 Nr. 7 BGB",
        "source": "Playbook PB-001",
    },
    {
        "risk": "high",
        "title": "Verkuerzte Widerrufsfrist (7 Tage)",
        "clause": "Der Kunde kann innerhalb von 7 Tagen vom Vertrag zuruecktreten.",
        "body": (
            "§355 Abs. 2 BGB schreibt fuer Verbraucher zwingend eine 14-taegige Widerrufsfrist "
            "vor. Eine Verkuerzung in AGB ist nach §307 BGB unwirksam; bei fehlender oder "
            "fehlerhafter Belehrung verlaengert sich die Frist sogar auf 12 Monate und 14 Tage."
        ),
        "redline": "Die Widerrufsfrist betraegt 14 Tage ab dem Tag, an dem der Verbraucher die Ware in Besitz genommen hat.",
        "statute": "§355 Abs. 2 BGB",
        "source": "Playbook PB-009",
    },
    {
        "risk": "medium",
        "title": "Mahngebuehren ueber dem zulaessigen Aufwand",
        "clause": "Bei Zahlungsverzug wird eine Mahngebuehr von 15 EUR je Mahnung berechnet.",
        "body": (
            "Mahnkosten duerfen nur den tatsaechlichen Aufwand abdecken (BGH-Rspr.: 2-3 EUR "
            "pro Mahnung). Pauschalbetraege von 15 EUR sind nach §309 Nr. 5 BGB und §307 BGB "
            "regelmaessig unwirksam."
        ),
        "redline": (
            "Bei Zahlungsverzug werden Verzugszinsen in gesetzlicher Hoehe (§288 BGB) "
            "berechnet. Mahnkosten in Hoehe der tatsaechlichen Aufwendungen, hoechstens "
            "jedoch 2,50 EUR je Mahnung, koennen geltend gemacht werden."
        ),
        "statute": "§309 Nr. 5 BGB",
        "source": "Playbook PB-015",
    },
    {
        "risk": "low",
        "title": "Salvatorische Klausel — within standard scope",
        "clause": (
            "Sollten einzelne Bestimmungen dieser AGB unwirksam sein, bleibt die Wirksamkeit "
            "der uebrigen Bestimmungen davon unberuehrt."
        ),
        "body": (
            "Standard-AGB-Klausel, die nach §306 BGB im Wesentlichen ohnehin bereits gilt. "
            "Keine Aenderung erforderlich."
        ),
        "redline": None,
        "statute": "§306 BGB",
        "source": "Within standard scope",
    },
]

RISK_TAG   = {"high": "risk-high",   "medium": "risk-medium",   "low": "risk-low"}
RISK_LABEL = {"high": "High",        "medium": "Medium",        "low": "Acceptable"}


def _analyze(pdf_bytes: bytes, filename: str) -> dict | None:
    """POST the PDF to the backend and return the parsed AnalysisReport dict."""
    try:
        resp = requests.post(
            f"{API_URL}/analyze",
            files={"file": (filename, pdf_bytes, "application/pdf")},
            timeout=120,
        )
        if resp.status_code == 200:
            return resp.json()
        st.error(f"Analysis failed ({resp.status_code}): {resp.json().get('detail', resp.text)}")
    except requests.exceptions.ConnectionError:
        st.error(
            f"Could not reach the backend at **{API_URL}**. "
            "Make sure the FastAPI server is running (`uvicorn app.main:app --reload`)."
        )
    except requests.exceptions.Timeout:
        st.error("The analysis took too long. Try a shorter AGB document or check the server.")
    return None

# ── HEADER ────────────────────────────────────────────────────────────────────
st.markdown('<div class="wordmark">Nova SBE · Applied AI</div>', unsafe_allow_html=True)
st.markdown('<h1 class="page-title">AGB Analyzer</h1>', unsafe_allow_html=True)
st.markdown(
    '<p class="page-sub">Upload your terms & conditions PDF to receive a structured '
    'analysis against German AGB-Recht (BGB §§ 305-310), consumer-protection statutes, '
    'and a curated playbook of common unfair-clause patterns.</p>',
    unsafe_allow_html=True,
)

# ── UPLOAD ────────────────────────────────────────────────────────────────────
uploaded_file = st.file_uploader("AGB document (PDF)", type="pdf", label_visibility="visible")

col_toggle, col_note = st.columns([2, 3])
with col_toggle:
    demo_mode = st.toggle("Use sample AGB", value=not bool(uploaded_file))
with col_note:
    st.markdown(
        "<p style='font-size:0.78rem;color:#9ca3af;margin-top:0.5rem'>"
        "Documents are not stored after the session ends.</p>",
        unsafe_allow_html=True,
    )

show_results = uploaded_file or demo_mode

# ── RESULTS ───────────────────────────────────────────────────────────────────
if show_results:
    if uploaded_file and not demo_mode:
        with st.spinner("Analyzing AGB…"):
            report = _analyze(uploaded_file.getvalue(), uploaded_file.name)
        if report is None:
            st.stop()
        findings = report["findings"]
        profile  = report.get("profile", "")
        brief    = report.get("brief", "")
    else:
        st.caption("Sample AGB: B2C e-commerce terms (DE) — for demonstration only.")
        findings = DEMO_FINDINGS
        profile  = "Sample Online-Shop GmbH · B2C · e-commerce (DE)"
        brief    = None

    st.markdown('<hr class="light">', unsafe_allow_html=True)

    if profile:
        st.markdown(
            f'<div class="section-label">{profile}</div>',
            unsafe_allow_html=True,
        )

    high_n   = sum(1 for f in findings if f["risk"] == "high")
    medium_n = sum(1 for f in findings if f["risk"] == "medium")
    low_n    = sum(1 for f in findings if f["risk"] == "low")

    st.markdown('<div class="section-label">Summary</div>', unsafe_allow_html=True)
    st.markdown(
        f"""
        <div class="summary-row">
            <div class="summary-item">
                <div class="summary-num red">{high_n}</div>
                <div class="summary-desc">Unwirksame Klauseln</div>
            </div>
            <div class="summary-item">
                <div class="summary-num amber">{medium_n}</div>
                <div class="summary-desc">Risikobehaftet</div>
            </div>
            <div class="summary-item">
                <div class="summary-num green">{low_n}</div>
                <div class="summary-desc">Within standard scope</div>
            </div>
            <div class="summary-item">
                <div class="summary-num">{len(findings)}</div>
                <div class="summary-desc">Clauses reviewed</div>
            </div>
        </div>
        """,
        unsafe_allow_html=True,
    )

    st.markdown('<div class="section-label">Findings</div>', unsafe_allow_html=True)

    for f in findings:
        tag   = RISK_TAG[f["risk"]]
        label = RISK_LABEL[f["risk"]]

        meta_parts = []
        if f["statute"]:
            meta_parts.append(f"<span>Statute: {f['statute']}</span>")
        if f["source"]:
            meta_parts.append(f"<span>Source: {f['source']}</span>")
        meta_html = '<div class="meta-line">' + "".join(meta_parts) + "</div>" if meta_parts else ""

        redline_html = ""
        if f["redline"]:
            redline_html = (
                f'<div class="redline-block">'
                f'<div class="redline-label">Vorgeschlagene Neufassung</div>'
                f'{f["redline"]}'
                f"</div>"
            )

        st.markdown(
            f"""
<div class="finding">
<div class="finding-header">
<span class="finding-title">{f['title']}</span>
<span class="risk-tag {tag}">{label}</span>
</div>
<div class="clause-text">{f['clause']}</div>
<div class="finding-body">{f['body']}</div>
{redline_html}
{meta_html}
</div>
            """,
            unsafe_allow_html=True,
        )

    st.markdown('<hr class="light">', unsafe_allow_html=True)
    st.markdown('<div class="section-label">Redline Brief</div>', unsafe_allow_html=True)

    with st.expander("View full brief"):
        if brief:
            brief_html = brief.replace("\n", "<br>")
            st.markdown(
                f'<div class="brief-box">{brief_html}</div>',
                unsafe_allow_html=True,
            )
            st.download_button(
                "Download brief",
                data=brief,
                file_name="agb_redline_brief.txt",
                mime="text/plain",
            )
        else:
            st.markdown(
                """
                <div class="brief-box">
                <strong>AGB:</strong> Sample_AGB_v1.pdf<br>
                <strong>Profile:</strong> Sample Online-Shop GmbH · B2C · e-commerce (DE)<br>
                <strong>Date:</strong> 14 May 2026<br><br>

                <strong>Priority redlines</strong><br><br>

                1. <strong>Haftungsausschluss (high priority).</strong>
                Klausel verstoesst gegen §309 Nr. 7 BGB. Beschraenken Sie die Haftungsfreizeichnung
                auf Faelle einfacher Fahrlaessigkeit und schliessen Sie Personenschaeden aus.<br><br>

                2. <strong>Widerrufsfrist (high priority).</strong>
                Die 7-Tage-Frist ist unwirksam. Setzen Sie sie auf 14 Tage und fuegen
                eine ordnungsgemaesse Widerrufsbelehrung bei.<br><br>

                3. <strong>Mahngebuehren (medium priority).</strong>
                Reduzieren Sie auf den tatsaechlichen Aufwand (max. 2,50 EUR pro Mahnung)
                oder verweisen Sie auf gesetzliche Verzugszinsen.<br><br>

                <strong>Within standard scope</strong><br><br>

                Salvatorische Klausel — keine Aenderung erforderlich.<br><br>

                <em style="color:#9ca3af;font-size:0.8rem;">
                For informational purposes only. This analysis does not constitute legal advice.
                </em>
                </div>
                """,
                unsafe_allow_html=True,
            )
            st.download_button(
                "Download brief",
                data=(
                    "AGB Analysis\n"
                    "Sample_AGB_v1.pdf · 14 May 2026\n\n"
                    "1. Haftungsausschluss — high priority\n"
                    "   §309 Nr. 7 BGB. Personenschaeden und grobe Fahrlaessigkeit ausnehmen.\n\n"
                    "2. Widerrufsfrist — high priority\n"
                    "   §355 Abs. 2 BGB. Auf 14 Tage anheben.\n\n"
                    "3. Mahngebuehren — medium priority\n"
                    "   §309 Nr. 5 BGB. Auf tatsaechlichen Aufwand reduzieren.\n\n"
                    "4. Salvatorische Klausel — within standard scope.\n"
                ),
                file_name="agb_redline_brief.txt",
                mime="text/plain",
            )

    st.markdown(
        '<div class="footer">AGB Analyzer · Nova SBE Applied AI · '
        'Not a substitute for legal advice.</div>',
        unsafe_allow_html=True,
    )
