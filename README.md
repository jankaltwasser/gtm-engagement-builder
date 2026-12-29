# SIGNAL LOOP · Engagement Builder für Google Tag Manager

Mit diesem Tag definierst du, welche Kombination von Aktionen als Engagement zählt. Auf einem Reiseportal könnte die Regel so aussehen. Jemand wechselt zum Anbieter und hat im selben Zeitfenster das Datum geändert oder die Hotelgalerie geöffnet. Drei Klicks auf die Galerie allein reichen nicht.

**Web-Container · 1.0.0-rc.1 · Manueller Import · Deutsche Oberfläche**

[Tag-Vorlage](template.tpl) · [Einrichtung und Testfälle](docs/ANLEITUNG.md) · [Lokaler Simulator](docs/index.html) · [Änderungen](CHANGELOG.md)

## Schnellstart

1. Lade [template.tpl](template.tpl) über die Download-Funktion der Datei herunter. Alternativ kannst du das Repository als ZIP herunterladen und entpacken.
2. Öffne in deinem GTM-Web-Container **Vorlagen → Tag-Vorlagen → Neu → ⋮ → Importieren**. Wähle die einzelne Datei `template.tpl`. Prüfe die Berechtigungen und starte im Editor die zehn Tests.
3. Lege nach dem Speichern einen Tag vom Typ **Engagement Builder | SIGNAL LOOP** an. Wähle **Website-Demo** mit den Standardeinstellungen für die aktuelle Seite.
4. Verwende einen Trigger vom Typ **Benutzerdefiniertes Ereignis** mit aktivierter Regex-Option und dem Muster `^sl_demo_(case|insight|cta|reset)$`. Lass den Tag **einmal pro Ereignis** auslösen.
5. Starte die Vorschau auf einer Testseite mit korrekt initialisiertem Consent Mode und erteilter Analytics-Freigabe. Prüfe vorab, welche anderen Tags auf die Test-Events reagieren könnten.

Gib die folgenden Pushes nacheinander in der Browserkonsole der verbundenen Testseite ein.

```js
window.dataLayer.push({ event: 'sl_demo_reset' });
window.dataLayer.push({ event: 'sl_demo_case' });
window.dataLayer.push({ event: 'sl_demo_case' });
window.dataLayer.push({ event: 'sl_demo_insight', read_percent: 74 });
window.dataLayer.push({ event: 'sl_demo_insight', read_percent: 75 });
window.dataLayer.push({ event: 'sl_demo_cta', target: 'contact' });
```

Der zweite Case-Aufruf zählt nicht erneut. Bei 75 Prozent ist die zweite Regel erfüllt. In Tag Assistant sollte jetzt genau ein eigenes Ereignis `sl_engaged` erscheinen. Der folgende CTA-Klick erzeugt im selben Zeitfenster kein zweites Signal.

**Ohne GTM ausprobieren.** Öffne nach dem Entpacken [docs/index.html](docs/index.html) in deinem Browser. Das Labor enthält den Code der Vorlage, lokale Ersatzfunktionen für die GTM-APIs und eine Testuhr. Es sendet keine Tracking-Events und lädt keine externen Ressourcen.

## Beispiel für ein Reiseportal

Wähle **Eigene Regeln → Mindestens N aus M** und setze die Schwelle auf **2**. Die folgenden Namen sind fiktiv. Die Konfiguration entspricht dem Szenario „Reiseportal“ im Simulator.

| Event | Parameter | Vergleich | Wert | Treffer | Pflicht |
| --- | --- | --- | --- | ---: | --- |
| `date_change` | leer | ist gleich | leer | 1 | Nein |
| `gallery_view` | `type` | ist gleich | `hotel` | 1 | Nein |
| `clickout` | `destination` | ist gleich | `partner` | 1 | Ja |

Verwende für diese drei Eingaben und den optionalen Test-Reset `^(date_change|gallery_view|clickout|sl_demo_reset)$`. Der Clickout zählt zur Schwelle. Er muss bei dieser Verknüpfung nicht zuletzt eintreten. Eine Sequenz eignet sich für eine feste Reihenfolge aller aufgeführten Schritte.

## Funktionsumfang

- **Schnellstart** mit zwei verschiedenen Event-Namen oder **2 bis 20 Regeln** mit je einem optionalen Filter, 1 bis 99 Treffern und optionaler Pflichtaktion.
- **Alle**, **N aus M** oder **Sequenz**. Ein Push liefert höchstens einen Treffer.
- Filter verwenden den zum aktuellen Ereignis gehörenden Push. Bei fehlender eindeutiger Zuordnung über Event-Name und `gtm.uniqueEventId` bleibt die Filterregel offen.
- **Festes Zeitfenster** ab dem ersten zählenden Treffer, standardmäßig 30 Minuten. Eine Aktion verlängert das Fenster nicht. Vollständige Navigation beendet den Seitenmodus.
- **Ausgabe** als eigenes Data-Layer-Event mit `sl_engagement`. Im Cookie-Modus kann die Ausgabe auf den gespeicherten Zustand beschränkt werden. Der Tag ruft selbst keine Analytics- oder Werbeplattform auf.

## Berechtigungen und Consent

Der Tag liest `event` und `gtm.uniqueEventId` aus dem GTM-Modell. Für Filter kopiert er bei einem passenden Event die globale Standard-Queue `dataLayer`. Die Schreibberechtigung dafür ermöglicht den Ergebnis-Push. Weitere Berechtigungen betreffen den internen Speicher, den Lesestatus von `analytics_storage`, die Vorschaukonsole und fünf fest definierte Cookie-Namen von `sl_eng_1` bis `sl_eng_5`.

**Setze den Consent-Default vor den Eingabe-Events.** Google behandelt einen nicht gesetzten Zustand bei [isConsentGranted](https://developers.google.com/tag-platform/tag-manager/templates/api#isconsentgranted) als erteilt. Für das optionale HTTPS-Cookie erwartet der Tag zusätzlich eine positive CMP-Variable. Reserviere je Profil einen eigenen Speicherplatz. Die [Anleitung](docs/ANLEITUNG.md) erklärt Widerruf, Cookie-Laufzeit, parallele Tabs und Einschränkungen.

## Tests und Stand

Starte im Stammverzeichnis mit Node.js 20 oder neuer die Prüfung. npm-Pakete sind nicht erforderlich.

```sh
node tests/pruefen.cjs
```

Der Test liest den Tag-Code direkt aus `template.tpl`, führt die eingebetteten Szenarien mit lokalen Ersatzfunktionen aus und prüft weitere Fälle einschließlich aller 243 Folgen aus fünf Aktionen mit drei Event-Typen. Er prüft auch den Codeabgleich mit dem Simulator und die Reiseportal-Beispiele. Führe diesen Test nur für vertrauenswürdige Vorlagen aus.

**Release Candidate.** Die lokalen Tests prüfen weder Googles Sandbox-Compiler noch die echten Berechtigungen. Import, eingebettete Tests im GTM-Editor und Vorschau mit dem eigenen Consent- und Data-Layer-Setup stehen vor dem Live-Einsatz an. Dieses Repository ist für den manuellen Import angelegt.

Erstellt von [Jan Kaltwasser](https://jankaltwasser.de/) · SIGNAL LOOP
