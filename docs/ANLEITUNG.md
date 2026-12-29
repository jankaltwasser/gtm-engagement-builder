# SIGNAL LOOP · Engagement Builder

**Web-Container · 1.0 RC1 · 22. Dezember 2026**

Ein Tag zählt ausgewählte Aktionen über mehrere GTM-Events hinweg. Sobald deine Definition erfüllt ist, erzeugt er einmal pro Zeitfenster ein eigenes Event oder speichert nur den Status. Du bestimmst, wie viele Regeln erfüllt sein müssen, welche zwingend sind und welche Reihenfolge gilt.

## 1. In zwei Minuten ausprobieren

Öffne [docs/index.html](index.html) lokal im Browser. Wähle **Website**, klicke zweimal auf **Case Study öffnen** und anschließend auf **Nur 40 % gelesen**. Du stehst immer noch bei einer erfüllten Regel. Klicke jetzt auf **Artikel bis 75 % lesen**. Rechts steht das erste `sl_engaged`. Eine weitere passende Aktion löst im selben Fenster kein zweites Signal aus.

Unter **Eigene Regeln** kannst du neue Szenarien entwerfen. Nach jeder Änderung **Regeln anwenden** wählen. **In GTM nachstellen** erzeugt die passende Trigger-Regex und Beispiel-Pushes. Übertrage deine Regeln manuell in den Tag. Der Simulator verwendet den Code aus der Vorlage, lokale Ersatzfunktionen für die GTM-APIs und eine Testuhr. Er hat keine Verbindung zu deiner Website, setzt keine echten Cookies und speichert keine Eingaben über einen Reload hinweg.

## 2. Den ersten Test in GTM aufsetzen

1. Verwende einen **Web-Container** in einem Test-Workspace. Gehe zu **Vorlagen → Tag-Vorlagen → Neu → ⋮ → Importieren**. Wähle `template.tpl`. Die Datei gehört in den Vorlageneditor.
2. Prüfe die Berechtigungen. Starte unter **Tests** alle zehn Szenarien. Speichere die Vorlage, sofern der Editor keine Fehler meldet.
3. Erstelle einen Tag vom Typ **Engagement Builder | SIGNAL LOOP**. Wähle **Website-Demo**. Behalte **Aktuelle Seite**, **30 Minuten**, Platz **1**, Profil **website_v1**, Ausgabe **sl_engaged** und Reset **sl_demo_reset** bei. Aktiviere die Diagnose für den Test.
4. Lege einen Trigger vom Typ **Benutzerdefiniertes Ereignis** an. Aktiviere die Verwendung eines regulären Ausdrucks und trage `^sl_demo_(case|insight|cta|reset)$` ein. Der Tag soll **einmal pro Ereignis** feuern. „Einmal pro Seite“ würde Folgeschritte abschneiden.
5. Prüfe in der Vorschau zuerst den Consent-Status. Initialisiere `analytics_storage` vor den Test-Events, beispielsweise mit dem Default `denied` und dem freigegebenen Zustand nach der Auswahl in der CMP. Verwende keine Option, die die Consent-Prüfung außer Kraft setzt.
6. Verbinde die Testseite mit Tag Assistant. Nutze die Konsole der verbundenen Seite. Behalte mögliche bestehende Catch-all-Tags im Blick, die auch Testdaten an reale Ziele senden könnten. Die Demo-Namen sind eigens für den Test gewählt.

### Testfolge

```js
window.dataLayer.push({ event: 'sl_demo_reset' });
window.dataLayer.push({ event: 'sl_demo_case' });                         // 1 von 3
window.dataLayer.push({ event: 'sl_demo_case' });                         // bleibt 1
window.dataLayer.push({ event: 'sl_demo_insight', read_percent: 74 });    // bleibt 1
window.dataLayer.push({ event: 'sl_demo_insight', read_percent: 75 });    // sl_engaged
window.dataLayer.push({ event: 'sl_demo_cta', target: 'contact' });       // kein zweites Signal
```

Der Tag kann bei allen Eingabe-Events erfolgreich laufen. Den Erfolg deiner Engagement-Regel erkennst du am **eigenen Ereignis** `sl_engaged` in der Ereignisliste. Im Tag Assistant steht es nach dem qualifizierenden Push. In der Vorschau zeigt die Browserkonsole bei aktivierter Diagnose den Zählerstand je Zeile an.

### Kontrolltest für alte Parameter

```js
window.dataLayer.push({ event: 'sl_demo_reset' });
window.dataLayer.push({ event: 'sl_demo_case', target: 'contact' });
window.dataLayer.push({ event: 'sl_demo_cta' });                        // target fehlt hier
window.dataLayer.push({ event: 'sl_demo_cta', target: 'contact' });     // erst jetzt sl_engaged
```

Bei einem Filter muss der Wert im aktuellen Push stehen. GTM kann im zusammengeführten Datenmodell noch `target` vom vorherigen Event kennen. Die Vorlage sucht deshalb in `window.dataLayer` nach einer eindeutigen Kombination aus Event-Name und `gtm.uniqueEventId`. Sie fällt bei fehlender Zuordnung nie auf alte Werte zurück.

## 3. Deine eigene Definition

### Schnellstart

Trage zwei unterschiedliche Event-Namen ein. Beide müssen innerhalb des Fensters auftreten. Welche Aktion zuerst erfolgt, ist egal. Für `case_study_view` und `contact_click` ist der Trigger beispielsweise `^(case_study_view|contact_click)$`. Die Namen sind Vorschläge. Gleiche sie mit den tatsächlichen Pushes auf deiner Website ab. Mit einem zusätzlichen Reset-Ereignis gehört auch dessen Name in die Regex.

### Empfohlener Pilot für jankaltwasser.de

Für eine erste fachliche Auswertung würde ich **Mindestens 2 aus 3** verwenden. Wer sich eine Referenz ansieht und einen Fachartikel zu mindestens 75 % durchscrollt, zeigt bereits Interesse. Ein Klick zum Kontakt kann alternativ eine dieser beiden Aktionen ersetzen. Die tatsächliche Anfrage bleibt ein eigener Messpunkt. Die Parameternamen sind Beispiele für deine Instrumentierung.

| Event-Name | Parameter | Vergleich | Wert | Treffer | Pflicht |
| --- | --- | --- | --- | ---: | --- |
| `case_study_view` | leer | ist gleich | leer | 1 | Nein |
| `insight_progress` | `read_percent` | ≥ Zahl | `75` | 1 | Nein |
| `cta_click` | `target` | ist gleich | `contact` | 1 | Nein |

Trigger-Regex `^(case_study_view|insight_progress|cta_click)$`. Leere das Reset-Feld für den produktiven Einsatz ohne manuellen Reset. Navigierst du dabei zwischen mehreren WordPress-Seiten, wähle nach dem Consent-Test den Cookie-Modus. Im Seitenmodus beginnt jeder vollständige Seitenaufruf neu.

Für einen zweiten, strengeren Vergleich kannst du einen zweiten Tag verwenden. Setze dort die CTA-Zeile auf Pflicht, die Profil-ID auf `contact_intent_v1`, den Platz auf **2** und das Ausgabe-Event auf `sl_contact_intent`. Achte darauf, dass der zweite Tag denselben Input wie der erste erhält. Vergleiche beide Definitionen später anhand echter Anfragen. Ein Kontaktklick ist noch keine Anfrage.

### Beispiel für ein Reiseportal

Mit **Mindestens 2 aus 3** und Pflicht für den Clickout lautet die Bedingung `clickout UND (date_change ODER gallery_view)`, jeweils mit den folgenden Filtern. Es handelt sich um neutrale Beispieldaten. Das Profil vergleicht keine Hotel-IDs zwischen zwei Pushes. Auch die Kombination aus einer Galerie von Hotel A und einem Clickout von Hotel B kann zählen.

| Event-Name | Parameter | Vergleich | Wert | Treffer | Pflicht |
| --- | --- | --- | --- | ---: | --- |
| `date_change` | leer | ist gleich | leer | 1 | Nein |
| `gallery_view` | `type` | ist gleich | `hotel` | 1 | Nein |
| `clickout` | `destination` | ist gleich | `partner` | 1 | Ja |

Wenn alle drei Aktionen erforderlich sind, wähle **Alle**. Wenn alle drei Schritte in einer festen Reihenfolge erfolgen sollen, wähle **Sequenz**. Bei einer Bedingung wie „Datum oder Galerie, dann Clickout“ kannst du die Alternative bereits auf der Website als gemeinsamen ersten Schritt erfassen und danach eine Sequenz aus zwei Zeilen bilden. Der Modus „N aus M“ erzwingt keine Reihenfolge.

## 4. Regeln und Grenzen

- **2 bis 20 Zeilen.** Jede zählt höchstens einmal zur Schwelle. Ein Push liefert höchstens einen Treffer. Bei 2 erforderlichen Treffern in Zeile 1 und 1 Treffer in Zeile 2 sind mindestens 3 Pushes nötig. Mehrere Aufrufe derselben Seite können für eine Wiederholungsregel zählen. Es gibt keine automatische Unterscheidung nach URL oder Produkt-ID.
- **Alle** akzeptiert jede Reihenfolge. **N aus M** zählt vollständige Regeln einschließlich aller Pflichtregeln. Sind drei Zeilen Pflicht, reichen zwei Treffer auch bei Schwelle 2 nicht aus. **Sequenz** zählt nur die nächste offene Zeile. Unpassende Pushes werden übersprungen.
- **Gleicher Event-Name in mehreren Zeilen** ist in einer Sequenz möglich. Bei anderen Modi sind eindeutige Gleichheitsfilter am selben Pfad erforderlich, z. B. `cta_click` mit `target = contact` und `target = download`. Für reine Wiederholungen genügt das Feld **Treffer** von 1 bis 99.
- **Parameter** bleiben leer, wenn nur der Name zählt. In diesem Fall den Vergleich auf „ist gleich“ belassen und keinen Wert eintragen. Pro Zeile gibt es einen Filter. Pfade wie `ecommerce.items.0.item_id` greifen auf verschachtelte Objekte und Array-Positionen zu. Ein wörtlicher Punkt im Schlüssel und Platzhalter werden nicht unterstützt.
- **Vergleiche** unterscheiden Groß- und Kleinschreibung. „Ist gleich“, „ist ungleich“, „enthält“, „beginnt mit“ und „einer von“ vergleichen Text. Werte für „einer von“ mit `|` trennen. 0 und false sind gültig. Fehlende Werte, null, Objekte und Arrays zählen auch bei „ungleich“ nicht. „Vorhanden“ erfordert einen nichtleeren skalaren Wert. Bei ≥ und ≤ Zahlen mit Dezimalpunkt verwenden, z. B. `49.95`.
- **Event-Namen** werden exakt verglichen. Als Eingabe sind Buchstaben, Ziffern, Unterstriche sowie nach dem ersten Zeichen Punkt, Bindestrich und Doppelpunkt möglich, maximal 100 Zeichen. `gtm.` ist reserviert. Um Punkte in einer Trigger-Regex wörtlich zu verwenden, mit `\.` maskieren. Für die Ausgabe mit einem Buchstaben beginnen und nur Buchstaben, Ziffern und Unterstriche verwenden, maximal 40 Zeichen.
- **Statische Konfiguration** verwenden. GTM-Variablen sind für die CMP-Freigabe vorgesehen. Geänderte Regeln, Zeitfenster oder Namen können einen neuen Zählerstand bewirken. Profil-ID bei fachlichen Änderungen versionieren.
- **Eingabeformat** ist der übliche `window.dataLayer.push({event: '…', ...})`. Für reine Namensregeln genügen der GTM-Event-Name und die ID. Parameterfilter lesen die Queue nur bei passenden Namen. Bei Filtern können abweichende Queue-Namen, gtag-Arguments, nicht kopierbare Objekte oder fehlende IDs dazu führen, dass ein Treffer ausbleibt. Große Data Layer in der Preview auf Laufzeit prüfen. Der Tag rekonstruiert keine vor seiner Auslösung verpassten Ereignisse.

## 5. Speicher und Consent

Das Fenster beginnt mit dem ersten zählenden Treffer und endet nach **1 bis 1.440 Minuten**. Voreinstellung sind 30 Minuten. Aktionen verlängern das Fenster nicht. Nach einem Erfolg bleiben die Zähler bis zum Ablauf oder Reset stehen. Eine neue Qualifikation wird erst im nächsten Fenster möglich. Diese Definition ist unabhängig von der GA4-Sitzung und von geräteübergreifenden Nutzern.

| Modus | Gültigkeit | Verfügbare Ausgabe |
| --- | --- | --- |
| Aktuelle Seite | GTM `templateStorage` im Dokument. Ein Reload beendet den Stand. SPA-Routen können ihn behalten. | Data-Layer-Event |
| First-Party-Cookie | Auf dem aktuellen HTTPS-Host über Seiten und Tabs bis zur verbleibenden Fensterdauer | Data-Layer-Event plus Cookie oder nur Cookie |

GTM dokumentiert für Web-Templates keine direkte `sessionStorage`-API. Diese Fassung verwendet keinen externen Code und kein Custom HTML. Ein Host-Cookie kann tabübergreifend wirken. Bei zeitgleichen Änderungen in zwei Tabs sind konkurrierende Schreibvorgänge möglich. Verwende das Signal nicht für transaktionale Garantien.

### Einwilligung prüfen

- Beide Modi prüfen `analytics_storage`. Google wertet einen **nicht gesetzten** Zustand bei `isConsentGranted` als erteilt. Stelle vor dem ersten Event explizite Defaults und korrekte CMP-Updates sicher. Ein korrekter Preview-Test umfasst den abgelehnten und den erteilten Zustand.
- Der Cookie-Modus verlangt zusätzlich eine GTM-Variable aus deiner CMP, die bei expliziter Analytics-Freigabe `true`, den Text `true` oder `granted` liefert. Andere Werte blockieren das Zählen und die Cookie-Zugriffe beim Tag-Aufruf. Verwende keinen konstanten Freigabewert.
- Nach dem ersten relevanten, freigegebenen Event beobachtet die Vorlage Änderungen von `analytics_storage` im aktuellen Dokument. Bei einem Wechsel auf abgelehnt löscht sie den eigenen Stand und im Cookie-Modus das eigene Cookie. Ein Widerruf auf einer anderen Seite vor dem ersten Tag-Aufruf ist damit nicht vollständig abgedeckt. Lass deine CMP die verwendeten Cookies bei Widerruf ebenfalls löschen. Bei einer erneuten Freigabe werden vergangene Events nicht nachgezählt.
- Die Vorlage selbst versendet keine Analyseanfragen. Für nachgelagerte Tags und den Einsatz auf deiner Website sind die jeweiligen Freigaben separat zu konfigurieren.

### Cookie lesen

Wähle für jedes parallele Profil einen eigenen Speicherplatz **1 bis 5**, auch bei mehreren Containern auf demselben Host. Das gewählte Cookie heißt `sl_eng_1` bis `sl_eng_5`. Der Code setzt es mit `Secure`, `SameSite=Lax`, Pfad `/`, ohne Domain-Attribut und mit der verbleibenden Laufzeit als Max-Age. Wenn das Schreiben oder Gegenlesen fehlschlägt, meldet der Tag einen Fehler und unterdrückt die Ausgabe.

Der Aufbau lautet `Status.Profil.Konfigurationsprüfwert.Startzeit.Zähler1.Zähler2…`. Eine **First-Party-Cookie-Variable** für `sl_eng_1` mit dem regulären Ausdruck `^1\.website_v1\.` erkennt das qualifizierte Profil. Der Wert `0` am Anfang steht für einen Zwischenstand. Nutze die Cookie-Variable auf Folge-Events. Für die sofortige Reaktion ist der eigene Event-Push vorgesehen. Die Vorlage speichert im Cookie keine Event-Parameterwerte, URLs oder Besucherkennungen. Verwende stets sachliche Profilnamen. Cookies sind clientseitig änderbar.

## 6. Ausgabe weiterverwenden

```json
{
  "event": "sl_engaged",
  "sl_engagement": {
    "profile": "website_v1",
    "qualified": true,
    "mode": "any",
    "matched": 2,
    "required": 2,
    "total": 3,
    "last_rule": 2,
    "elapsed_ms": 18000,
    "window_minutes": 30,
    "scope": "page"
  }
}
```

`last_rule` ist die Nummer der abschließenden Zeile ab 1. `elapsed_ms` misst den Abstand vom ersten zählenden Treffer. Die Zahl im Beispiel ist illustrativ. Nutze für einen nachgelagerten Tag einen separaten Trigger auf exakt `sl_engaged` und beispielsweise Datenebenenvariablen Version 2 für `sl_engagement.profile` und `sl_engagement.elapsed_ms`. Lies den Status des Pushes nur an diesem Event aus. Werte können im GTM-Datenmodell auf späteren Events noch vorhanden sein.

Für den Piloten reicht Tag Assistant. Prüfe vor einem späteren Versand an GA4 oder Ads die fachliche Qualität und die jeweilige Consent-Konfiguration. Der Tag erstellt keine Conversion und ändert keine GA4-Definition.

## 7. Prüfliste vor einem Live-Einsatz

- [ ] Vorlage importiert, ohne Compilerfehler gespeichert und zehn Tests im GTM-Editor bestanden.
- [ ] Demo mit zwei passenden Aktionen erzeugt genau ein Event. Zwei gleiche Aktionen genügen nicht.
- [ ] Kontrolltest ohne aktuellen Parameter, falscher Filter und falsche Reihenfolge erzeugen kein Signal.
- [ ] Consent abgelehnt, erteilt und widerrufen getestet. Reset und Reload in beiden Speicherarten geprüft.
- [ ] Cookie auf HTTPS nach Navigation verifiziert. Mit einminütigem Fenster Ablauf geprüft.
- [ ] Eigene echte Pushes, getrennte Speicherplätze, Trigger und nachgelagerte Tags kontrolliert. Demo-Trigger und Test-Ziele vor produktiver Nutzung entfernt.

**Lokaler Prüfstand.** Vom Stammverzeichnis des Repositorys aus laufen mit `node tests/pruefen.cjs` insgesamt 48 Prüfungen direkt gegen die ausgelieferte Vorlage. Darin enthalten sind die zehn eingebetteten Editor-Szenarien und eine Prüfung aller 243 Folgen der Länge fünf für drei Event-Typen. Der Simulator wurde in Chromium in vier Breiten geprüft. Die lokalen Tests verwenden Ersatzfunktionen. Der reale GTM-Import, die Google-Berechtigungsprüfung, die CMP und die Live-Website sind noch offen.

## Technische Referenzen

- [Google · Vorlagen importieren und exportieren](https://developers.google.com/tag-platform/tag-manager/templates?hl=de)
- [Google · APIs für Web-Templates, Consent und Speicher](https://developers.google.com/tag-platform/tag-manager/templates/api)
- [Google · Berechtigungen der Vorlage](https://developers.google.com/tag-platform/tag-manager/templates/permissions)
- [Google · Tests und Grenzen gemockter APIs](https://developers.google.com/tag-platform/tag-manager/templates/tests)
- [Google · Verarbeitung des Data Layers](https://developers.google.com/tag-platform/devguides/datalayer)
- [Simo Ahava · Zuordnung von Parametern zum auslösenden Push](https://www.simoahava.com/custom-templates/data-layer-picker/)
