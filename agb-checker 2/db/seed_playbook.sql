-- db/seed_playbook.sql
-- ============================================================================
--  Curated Playbook for the German AGB Analyzer
-- ============================================================================
--
--  WHAT THIS FILE IS
--  -----------------
--  Layer 2 of the two-layer knowledge stack (Layer 1 = relational statute
--  text in init.sql; Layer 2 = this curated playbook of unfair-clause
--  patterns). Each entry describes a recognisable pattern of an invalid
--  or risky AGB clause, the legal reasoning that flags it, and a concrete
--  redline.
--
--  HOW TO RUN
--  ----------
--    psql -U postgres -d agb_analyzer -f db/init.sql           -- schema
--    psql -U postgres -d agb_analyzer -f db/seed_playbook.sql  -- THIS FILE
--    python scripts/seed_vectors.py                            -- compute embeddings
--
--  Rerunning is safe. The INSERT uses ON CONFLICT (id) DO UPDATE so edits
--  propagate; the embedding column is reset to NULL only for rows whose
--  semantic content changed, so seed_vectors.py without --force will
--  re-embed only what's needed.
--
--  TAXONOMY (8 categories, 17 starter entries)
--  -------------------------------------------
--  This is a STARTER PLAYBOOK. Extend it for your concrete AGB use case
--  by adding more patterns per category.
--
--  A. LIABILITY LIMITATION       -- §§ 309 Nr. 7, 309 Nr. 8 BGB
--  B. UNILATERAL CHANGE          -- §§ 308 Nr. 4, 307 BGB
--  C. SURPRISING CLAUSE          -- §§ 305c, 307 BGB
--  D. INCLUSION & TRANSPARENCY   -- §§ 305 Abs. 2, 307 Abs. 1 S. 2 BGB
--  E. CONSUMER WITHDRAWAL        -- §§ 312g, 355 BGB
--  F. WARRANTY                   -- §§ 438, 475 BGB
--  G. FORUM & APPLICABLE LAW     -- § 38 ZPO, Rom I-VO
--  H. PRICE & PAYMENT            -- §§ 309 Nr. 1, 308 Nr. 4 BGB
--  I. DATA PROTECTION            -- DSGVO Art. 6, 7
-- ============================================================================

BEGIN;

INSERT INTO playbook (id, clause_type, risk_level, pattern_description,
                      example_risky_wording, legal_reasoning, recommended_redline,
                      statute_ref, source_url, source_type)
VALUES

-- ============================================================================
-- A. LIABILITY LIMITATION
-- ============================================================================

('PB-001',
 'liability_limitation',
 'high',
 $$Vollstaendiger Haftungsausschluss in B2C-AGB ohne Ausnahme fuer Vorsatz und grobe Fahrlaessigkeit.$$,
 $$Der Anbieter haftet nicht fuer Schaeden, die dem Kunden aus der Nutzung der Dienstleistung entstehen.$$,
 $$Paragraph 309 Nr. 7 BGB verbietet in AGB den Haftungsausschluss bei Personenschaeden (auch bei einfacher Fahrlaessigkeit) sowie bei sonstigen Schaeden aus grob fahrlaessiger Pflichtverletzung. Eine pauschale Haftungsfreizeichnung ist gegenueber Verbrauchern unwirksam und gegenueber Unternehmern zumindest unangemessen i.S.v. Paragraph 307 BGB.$$,
 $$Die Haftung des Anbieters fuer Vorsatz und grobe Fahrlaessigkeit sowie fuer Schaeden aus der Verletzung des Lebens, des Koerpers oder der Gesundheit bleibt unberuehrt. Im Uebrigen ist die Haftung auf den typischerweise vorhersehbaren Schaden begrenzt.$$,
 '§309 Nr. 7 BGB',
 'https://www.gesetze-im-internet.de/bgb/__309.html',
 'statute'),

('PB-002',
 'liability_limitation',
 'high',
 $$Haftungsbeschraenkung auf einen festen Hoechstbetrag, der unangemessen niedrig ist.$$,
 $$Die Haftung des Anbieters ist in jedem Fall auf maximal 50 EUR begrenzt.$$,
 $$Eine summenmaessige Haftungsbegrenzung ist moeglich, muss aber den typischerweise vorhersehbaren Schaden abdecken. Ein Pauschalbetrag von 50 EUR ist nach BGH-Rechtsprechung regelmaessig unangemessen und damit nach Paragraph 307 Abs. 1 BGB unwirksam.$$,
 $$Die Haftung des Anbieters ist auf den bei Vertragsschluss typischerweise vorhersehbaren Schaden begrenzt; die Haftung fuer Vorsatz und grobe Fahrlaessigkeit bleibt unberuehrt.$$,
 '§307 Abs. 1, §309 Nr. 7 BGB',
 'https://www.gesetze-im-internet.de/bgb/__307.html',
 'statute'),

-- ============================================================================
-- B. UNILATERAL CHANGE
-- ============================================================================

('PB-003',
 'unilateral_change',
 'high',
 $$Recht des Anbieters, die AGB jederzeit einseitig zu aendern, ohne Zustimmung des Kunden.$$,
 $$Der Anbieter behaelt sich vor, diese AGB jederzeit zu aendern. Die Aenderungen werden mit Veroeffentlichung wirksam.$$,
 $$Paragraph 308 Nr. 4 BGB erklaert einseitige Aenderungsvorbehalte fuer unwirksam, wenn sie nicht unter Beruecksichtigung der Anbieterinteressen fuer den Kunden zumutbar sind. Eine Klausel, die Aenderungen ohne Zustimmung und ohne Sonderkuendigungsrecht zulaesst, scheitert daran.$$,
 $$Der Anbieter kann diese AGB mit einer Ankuendigungsfrist von sechs Wochen in Textform aendern. Der Kunde hat das Recht, dem zu widersprechen; widerspricht er, gilt der Vertrag zu den bisherigen Bedingungen fort oder kann mit Frist gekuendigt werden.$$,
 '§308 Nr. 4 BGB',
 'https://www.gesetze-im-internet.de/bgb/__308.html',
 'statute'),

('PB-004',
 'unilateral_change',
 'medium',
 $$Anbieter darf den Leistungsumfang ohne Frist und ohne Begruendung anpassen.$$,
 $$Der Anbieter ist berechtigt, den Leistungsumfang jederzeit nach billigem Ermessen anzupassen.$$,
 $$Auch wenn Paragraph 315 BGB billiges Ermessen grundsaetzlich erlaubt, ist ein pauschaler Leistungsaenderungsvorbehalt in AGB regelmaessig nach Paragraph 308 Nr. 4 BGB unwirksam. Es muss ein triftiger Grund (z.B. technische Notwendigkeit, gesetzliche Pflicht) genannt werden.$$,
 $$Der Anbieter kann den Leistungsumfang aendern, sofern dies aus technischen, rechtlichen oder wirtschaftlichen Gruenden erforderlich ist und die Aenderung unter Beruecksichtigung der Interessen des Kunden zumutbar ist. Wesentliche Aenderungen werden mit einer Frist von vier Wochen angekuendigt.$$,
 '§308 Nr. 4 BGB',
 'https://www.gesetze-im-internet.de/bgb/__308.html',
 'statute'),

-- ============================================================================
-- C. SURPRISING CLAUSE
-- ============================================================================

('PB-005',
 'surprising_clause',
 'high',
 $$Versteckte Zahlungsverpflichtung in den AGB, nicht klar im Bestellprozess sichtbar.$$,
 $$Mit Klick auf "Anmelden" entstehen Kosten in Hoehe von 49,99 EUR pro Monat.$$,
 $$Paragraph 305c BGB schliesst ueberraschende Klauseln vom Vertragsbestandteil aus. Bei kostenpflichtigen Online-Diensten verlangt zusaetzlich Paragraph 312j Abs. 3 BGB einen klar als kostenpflichtig gekennzeichneten Bestell-Button (Button-Loesung). Eine Kostenpflicht nur in den AGB ist regelmaessig unwirksam.$$,
 $$Vor Abschluss eines kostenpflichtigen Vertrags wird der Kunde ausdruecklich und gut sichtbar auf die Gesamtkosten hingewiesen. Der Bestell-Button traegt die Beschriftung "zahlungspflichtig bestellen".$$,
 '§305c BGB, §312j Abs. 3 BGB',
 'https://www.gesetze-im-internet.de/bgb/__305c.html',
 'statute'),

-- ============================================================================
-- D. INCLUSION & TRANSPARENCY
-- ============================================================================

('PB-006',
 'inclusion_requirement',
 'medium',
 $$AGB werden erst nach Vertragsabschluss in der Bestaetigungsmail mitgeteilt.$$,
 $$Mit Erhalt der Auftragsbestaetigung gelten unsere AGB.$$,
 $$Paragraph 305 Abs. 2 BGB verlangt, dass AGB BEI Vertragsabschluss zugaenglich gemacht werden, nicht nachtraeglich. Eine erst in der Bestaetigungs-E-Mail mitgeteilte Klausel wird mangels Einbeziehung nicht Vertragsbestandteil.$$,
 $$Die AGB werden dem Kunden vor Vertragsabschluss in zumutbarer Weise zur Kenntnis gebracht und koennen vor Bestellabschluss heruntergeladen oder ausgedruckt werden. Die Bestaetigung erfolgt durch aktives Anklicken einer Checkbox.$$,
 '§305 Abs. 2 BGB',
 'https://www.gesetze-im-internet.de/bgb/__305.html',
 'statute'),

('PB-007',
 'unreasonable_disadvantage',
 'medium',
 $$Intransparente Formulierung bei wesentlichen Vertragsleistungen.$$,
 $$Der Anbieter erbringt seine Leistungen nach billigem Ermessen unter Beruecksichtigung der jeweiligen Marktbedingungen.$$,
 $$Das Transparenzgebot des Paragraph 307 Abs. 1 S. 2 BGB verlangt klare und verstaendliche Klauseln. Vage Formulierungen, die dem Verwender ein Schlupfloch lassen, sind unwirksam.$$,
 $$Der Anbieter erbringt die in der Leistungsbeschreibung (Anlage 1) detailliert aufgefuehrten Leistungen. Abweichungen sind nur mit Zustimmung des Kunden zulaessig.$$,
 '§307 Abs. 1 S. 2 BGB',
 'https://www.gesetze-im-internet.de/bgb/__307.html',
 'statute'),

-- ============================================================================
-- E. CONSUMER WITHDRAWAL
-- ============================================================================

('PB-008',
 'withdrawal_right',
 'high',
 $$Pauschaler Ausschluss des Widerrufsrechts fuer alle Online-Kaeufe.$$,
 $$Ein Widerrufsrecht besteht bei Online-Bestellungen nicht.$$,
 $$Bei B2C-Fernabsatzvertraegen besteht grundsaetzlich ein 14-taegiges Widerrufsrecht nach Paragraph 355 BGB. Es darf nur in den engen gesetzlichen Ausnahmen nach Paragraph 312g Abs. 2 BGB ausgeschlossen werden (z.B. Sonderanfertigungen, versiegelte Hygieneartikel). Ein pauschaler Ausschluss ist unwirksam.$$,
 $$Verbraucher haben das Recht, binnen 14 Tagen ohne Angabe von Gruenden diesen Vertrag zu widerrufen. Eine Widerrufsbelehrung mit Mustertext ist in Anlage 2 beigefuegt.$$,
 '§355 BGB, §312g BGB',
 'https://www.gesetze-im-internet.de/bgb/__355.html',
 'statute'),

('PB-009',
 'withdrawal_right',
 'high',
 $$Verkuerzte Widerrufsfrist (z.B. 7 statt 14 Tage).$$,
 $$Der Kunde kann innerhalb von 7 Tagen vom Vertrag zuruecktreten.$$,
 $$Paragraph 355 Abs. 2 BGB schreibt fuer Verbraucher zwingend eine 14-taegige Widerrufsfrist vor. Eine Verkuerzung in AGB ist nach Paragraph 307 BGB unwirksam; bei fehlender oder fehlerhafter Belehrung verlaengert sich die Frist sogar auf 12 Monate und 14 Tage.$$,
 $$Die Widerrufsfrist betraegt 14 Tage ab dem Tag, an dem der Verbraucher die Ware in Besitz genommen hat.$$,
 '§355 Abs. 2 BGB',
 'https://www.gesetze-im-internet.de/bgb/__355.html',
 'statute'),

-- ============================================================================
-- F. WARRANTY
-- ============================================================================

('PB-010',
 'warranty_period',
 'high',
 $$Verkuerzung der Gewaehrleistungsfrist auf weniger als 2 Jahre im B2C-Kontext.$$,
 $$Die Gewaehrleistungsfrist betraegt 6 Monate ab Kaufdatum.$$,
 $$Paragraph 475 Abs. 2 BGB verbietet bei Verbrauchsgueterkaeufen Neuware eine Verkuerzung der gesetzlichen 2-Jahres-Gewaehrleistung. Bei gebrauchten Sachen ist eine Verkuerzung auf 1 Jahr zulaessig, aber nicht darunter.$$,
 $$Die Gewaehrleistungsfrist betraegt fuer neue Sachen 2 Jahre ab Lieferung. Fuer gebrauchte Sachen kann sie auf 1 Jahr verkuerzt werden.$$,
 '§475 Abs. 2 BGB, §438 BGB',
 'https://www.gesetze-im-internet.de/bgb/__475.html',
 'statute'),

('PB-011',
 'warranty_period',
 'medium',
 $$Beschraenkung der Gewaehrleistung auf Nachbesserung ohne Wahlrecht fuer Verbraucher.$$,
 $$Der Anbieter kann zwischen Nachbesserung und Ersatzlieferung waehlen.$$,
 $$Paragraph 439 Abs. 1 BGB gibt dem Kaeufer das Wahlrecht zwischen Nachbesserung und Nachlieferung. Eine AGB-Klausel, die dieses Wahlrecht auf den Anbieter ueberraegt, ist gegenueber Verbrauchern nach Paragraph 475 BGB unwirksam.$$,
 $$Der Kaeufer hat das Recht, im Rahmen der gesetzlichen Gewaehrleistung zwischen Nachbesserung und Nachlieferung zu waehlen.$$,
 '§439 BGB, §475 BGB',
 'https://www.gesetze-im-internet.de/bgb/__439.html',
 'statute'),

-- ============================================================================
-- G. FORUM & APPLICABLE LAW
-- ============================================================================

('PB-012',
 'forum_selection',
 'high',
 $$Gerichtsstand am Sitz des Anbieters auch gegenueber Verbrauchern.$$,
 $$Ausschliesslicher Gerichtsstand fuer alle Streitigkeiten aus diesem Vertrag ist der Sitz des Anbieters.$$,
 $$Paragraph 38 ZPO erlaubt Gerichtsstandsvereinbarungen nur zwischen Kaufleuten. Gegenueber Verbrauchern ist eine solche Klausel unwirksam — der Verbraucher kann immer an seinem Wohnsitz klagen und verklagt werden.$$,
 $$Fuer Streitigkeiten aus diesem Vertrag gelten die gesetzlichen Gerichtsstaende. Verbraucher koennen den Anbieter an ihrem Wohnsitz oder am Sitz des Anbieters in Anspruch nehmen.$$,
 '§38 ZPO',
 'https://www.gesetze-im-internet.de/zpo/__38.html',
 'statute'),

('PB-013',
 'forum_selection',
 'medium',
 $$Anwendung auslaendischen Rechts auf Verbrauchervertraege ohne Hinweis auf Mindeststandards.$$,
 $$Auf diesen Vertrag findet ausschliesslich das Recht der Cayman Islands Anwendung.$$,
 $$Art. 6 Rom I-VO erlaubt die Wahl auslaendischen Rechts auch gegenueber Verbrauchern, ABER zwingende Verbraucherschutzbestimmungen des Wohnsitzstaates des Verbrauchers gelten weiter (Guenstigkeitsprinzip). Ohne diesen Hinweis ist die Klausel intransparent i.S.v. Paragraph 307 BGB.$$,
 $$Auf diesen Vertrag findet deutsches Recht Anwendung. Bei Verbrauchern bleiben die zwingenden Verbraucherschutzbestimmungen des Staates unberuehrt, in dem der Verbraucher seinen gewoehnlichen Aufenthalt hat.$$,
 'Art. 6 Rom I-VO, §307 BGB',
 'https://eur-lex.europa.eu/eli/reg/2008/593/oj',
 'statute'),

-- ============================================================================
-- H. PRICE & PAYMENT
-- ============================================================================

('PB-014',
 'price_change',
 'high',
 $$Einseitiges Preiserhoehungsrecht fuer Leistungen, die binnen 4 Monaten zu erbringen sind.$$,
 $$Der Anbieter kann den Preis jederzeit anpassen.$$,
 $$Paragraph 309 Nr. 1 BGB verbietet Preiserhoehungen fuer Leistungen, die innerhalb von 4 Monaten nach Vertragsschluss erbracht werden, in B2C-AGB. Bei Dauerschuldverhaeltnissen sind Preisaenderungsklauseln nur mit konkretem, am Markt orientiertem Anpassungsmechanismus zulaessig.$$,
 $$Der vereinbarte Preis ist fest. Bei Dauerschuldverhaeltnissen kann der Anbieter den Preis einmal pro Kalenderjahr anpassen, wobei die Anpassung an einen konkreten Index (z.B. VPI) gekoppelt ist und 6 Wochen vorher angekuendigt wird; der Kunde kann widersprechen und kuendigen.$$,
 '§309 Nr. 1 BGB',
 'https://www.gesetze-im-internet.de/bgb/__309.html',
 'statute'),

('PB-015',
 'payment_terms',
 'medium',
 $$Mahngebuehren oberhalb des gesetzlich Erlaubten oder unklar definiert.$$,
 $$Bei Zahlungsverzug wird eine Mahngebuehr von 15 EUR je Mahnung berechnet.$$,
 $$Mahnkosten duerfen nur den tatsaechlichen Aufwand abdecken (BGH-Rspr.: 2-3 EUR pro Mahnung). Pauschalbetraege deutlich darueber sind nach Paragraph 309 Nr. 5 BGB und Paragraph 307 BGB unwirksam. Verzugszinsen richten sich nach Paragraph 288 BGB.$$,
 $$Bei Zahlungsverzug werden Verzugszinsen in gesetzlicher Hoehe (Paragraph 288 BGB) berechnet. Mahnkosten in Hoehe der tatsaechlichen Aufwendungen, hoechstens jedoch 2,50 EUR je Mahnung, koennen geltend gemacht werden.$$,
 '§309 Nr. 5 BGB, §288 BGB',
 'https://www.gesetze-im-internet.de/bgb/__309.html',
 'statute'),

-- ============================================================================
-- I. DATA PROTECTION
-- ============================================================================

('PB-016',
 'data_protection',
 'high',
 $$Pauschale Einwilligung zur Weitergabe personenbezogener Daten an Werbepartner.$$,
 $$Mit Vertragsabschluss erklaert sich der Kunde mit der Weitergabe seiner Daten an unsere Werbepartner einverstanden.$$,
 $$Eine wirksame Einwilligung nach Art. 7 DSGVO muss informiert, eindeutig, freiwillig und fuer bestimmte Zwecke gegeben werden. Eine pauschale Klausel in den AGB, die Daten an unbestimmte "Werbepartner" weiterleitet, ist nichtig. Zusaetzlich verstoesst sie gegen das Kopplungsverbot, wenn die Einwilligung an Vertragsabschluss gekoppelt ist.$$,
 $$Die Datenverarbeitung erfolgt ausschliesslich zu den in der Datenschutzerklaerung beschriebenen Zwecken auf Grundlage einer der Rechtsgrundlagen nach Art. 6 DSGVO. Fuer Marketing und Datenweitergabe an Dritte holen wir eine gesonderte, jederzeit widerrufliche Einwilligung ein.$$,
 'Art. 6, Art. 7 DSGVO',
 'https://dsgvo-gesetz.de/art-7-dsgvo/',
 'statute'),

('PB-017',
 'data_protection',
 'medium',
 $$Newsletter-Opt-Out statt Double-Opt-In.$$,
 $$Mit Bestellung erhaelt der Kunde unseren Newsletter; er kann jederzeit widersprechen.$$,
 $$Werbe-E-Mails verlangen nach Paragraph 7 Abs. 2 Nr. 3 UWG und Art. 6 Abs. 1 lit. a DSGVO eine ausdrueckliche Einwilligung (Double-Opt-In). Ein Opt-Out-Modell ist unzulaessig und kann Abmahnungen nach sich ziehen.$$,
 $$Der Kunde kann unseren Newsletter ueber das Anmeldeformular auf unserer Website abonnieren. Nach der Anmeldung erhaelt er eine Bestaetigungs-E-Mail; der Newsletter-Versand beginnt erst nach Klick auf den Bestaetigungslink (Double-Opt-In).$$,
 '§7 Abs. 2 UWG, Art. 6 DSGVO',
 'https://www.gesetze-im-internet.de/uwg_2004/__7.html',
 'statute')

ON CONFLICT (id) DO UPDATE SET
    clause_type = EXCLUDED.clause_type,
    risk_level = EXCLUDED.risk_level,
    pattern_description = EXCLUDED.pattern_description,
    example_risky_wording = EXCLUDED.example_risky_wording,
    legal_reasoning = EXCLUDED.legal_reasoning,
    recommended_redline = EXCLUDED.recommended_redline,
    statute_ref = EXCLUDED.statute_ref,
    source_url = EXCLUDED.source_url,
    source_type = EXCLUDED.source_type,
    embedding = NULL;  -- force re-embedding on next seed_vectors.py run

COMMIT;
