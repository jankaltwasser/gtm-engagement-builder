___TERMS_OF_SERVICE___

By creating or modifying this file you agree to Google Tag Manager's Community
Template Gallery Developer Terms of Service available at
https://developers.google.com/tag-manager/gallery-tos (or such other URL as
Google may provide), as modified from time to time.


___INFO___

{
  "type": "TAG",
  "id": "cvt_temp_public_id",
  "version": 1,
  "securityGroups": [],
  "displayName": "Engagement Builder | SIGNAL LOOP",
  "categories": [
    "ANALYTICS",
    "UTILITY"
  ],
  "description": "Qualifiziert Engagement anhand von mindestens zwei Aktionen. Unterstützt Parameter, Pflichtaktionen, Wiederholungen, Sequenzen und ein festes Zeitfenster.",
  "containerContexts": [
    "WEB"
  ]
}


___TEMPLATE_PARAMETERS___

[
  {
    "type": "SELECT",
    "name": "source",
    "displayName": "Wie möchtest du Engagement definieren?",
    "simpleValueType": true,
    "macrosInSelect": false,
    "selectItems": [
      {
        "value": "simple",
        "displayValue": "Schnellstart · zwei Event-Namen"
      },
      {
        "value": "advanced",
        "displayValue": "Eigene Regeln · mit optionalem Parameterfilter"
      },
      {
        "value": "demo",
        "displayValue": "Website-Demo · 2 aus 3 Testaktionen"
      }
    ],
    "defaultValue": "simple"
  },
  {
    "type": "GROUP",
    "name": "simpleGroup",
    "displayName": "Zwei unterschiedliche Events",
    "groupStyle": "ZIPPY_OPEN",
    "subParams": [
      {
        "type": "TEXT",
        "name": "first",
        "displayName": "Event A",
        "simpleValueType": true,
        "valueHint": "case_study_view",
        "valueValidators": [
          {
            "type": "NON_EMPTY"
          }
        ]
      },
      {
        "type": "TEXT",
        "name": "second",
        "displayName": "Event B",
        "simpleValueType": true,
        "valueHint": "contact_click",
        "valueValidators": [
          {
            "type": "NON_EMPTY"
          }
        ]
      },
      {
        "type": "LABEL",
        "name": "eitherOrder",
        "displayName": "Beide Events müssen im Zeitfenster auftreten. Die Reihenfolge ist egal."
      }
    ],
    "enablingConditions": [
      {
        "paramName": "source",
        "paramValue": "simple",
        "type": "EQUALS"
      }
    ]
  },
  {
    "type": "GROUP",
    "name": "advancedGroup",
    "displayName": "Welche Aktionen zählen?",
    "groupStyle": "ZIPPY_OPEN",
    "subParams": [
      {
        "type": "SELECT",
        "name": "mode",
        "displayName": "Verknüpfung",
        "simpleValueType": true,
        "macrosInSelect": false,
        "selectItems": [
          {
            "value": "all",
            "displayValue": "Alle · beliebige Reihenfolge"
          },
          {
            "value": "any",
            "displayValue": "Mindestens N aus M"
          },
          {
            "value": "sequence",
            "displayValue": "Alle · in Tabellenreihenfolge"
          }
        ],
        "defaultValue": "all",
        "help": "Eine Sequenz ignoriert unpassende Zwischenschritte. Ein Push liefert höchstens einen Treffer."
      },
      {
        "type": "TEXT",
        "name": "threshold",
        "displayName": "Mindestzahl erfüllter Regeln",
        "simpleValueType": true,
        "defaultValue": "2",
        "help": "Mindestens zwei. Wiederholungen einer Regel erhöhen die Regelanzahl nicht.",
        "enablingConditions": [
          {
            "paramName": "mode",
            "paramValue": "any",
            "type": "EQUALS"
          }
        ],
        "valueValidators": [
          {
            "type": "NON_EMPTY"
          },
          {
            "type": "REGEX",
            "args": [
              "^([2-9]|1[0-9]|20)$"
            ],
            "errorMessage": "2 bis 20 eintragen."
          }
        ]
      },
      {
        "type": "PARAM_TABLE",
        "name": "rules",
        "displayName": "Regeln",
        "paramTableColumns": [
          {
            "param": {
              "type": "TEXT",
              "name": "eventName",
              "displayName": "Event-Name",
              "simpleValueType": true,
              "valueHint": "cta_click",
              "valueValidators": [
                {
                  "type": "NON_EMPTY"
                }
              ]
            },
            "isUnique": false
          },
          {
            "param": {
              "type": "TEXT",
              "name": "path",
              "displayName": "Parameter (optional)",
              "simpleValueType": true,
              "valueHint": "button.target",
              "help": "Nur aus demselben Push. Für Arrays z. B. ecommerce.items.0.item_id."
            },
            "isUnique": false
          },
          {
            "param": {
              "type": "SELECT",
              "name": "op",
              "displayName": "Vergleich",
              "simpleValueType": true,
              "macrosInSelect": false,
              "selectItems": [
                {
                  "value": "eq",
                  "displayValue": "ist gleich"
                },
                {
                  "value": "neq",
                  "displayValue": "ist ungleich"
                },
                {
                  "value": "contains",
                  "displayValue": "enthält"
                },
                {
                  "value": "starts",
                  "displayValue": "beginnt mit"
                },
                {
                  "value": "in",
                  "displayValue": "ist einer von (a|b)"
                },
                {
                  "value": "gte",
                  "displayValue": "≥ Zahl"
                },
                {
                  "value": "lte",
                  "displayValue": "≤ Zahl"
                },
                {
                  "value": "exists",
                  "displayValue": "ist vorhanden"
                }
              ],
              "defaultValue": "eq",
              "help": "Ohne Parameter „ist gleich“ beibehalten. Zahlen mit Dezimalpunkt."
            },
            "isUnique": false
          },
          {
            "param": {
              "type": "TEXT",
              "name": "value",
              "displayName": "Wert",
              "simpleValueType": true,
              "valueHint": "contact",
              "help": "Bei „ist vorhanden“ oder ohne Parameter leer lassen. Groß- und Kleinschreibung beachten."
            },
            "isUnique": false
          },
          {
            "param": {
              "type": "TEXT",
              "name": "min",
              "displayName": "Treffer",
              "simpleValueType": true,
              "defaultValue": "1",
              "help": "Wie oft muss diese Aktion vorliegen? 1 bis 99.",
              "valueValidators": [
                {
                  "type": "NON_EMPTY"
                },
                {
                  "type": "REGEX",
                  "args": [
                    "^[1-9][0-9]?$"
                  ],
                  "errorMessage": "1 bis 99 angeben."
                }
              ]
            },
            "isUnique": false
          },
          {
            "param": {
              "type": "SELECT",
              "name": "must",
              "displayName": "Pflicht bei N aus M",
              "simpleValueType": true,
              "macrosInSelect": false,
              "selectItems": [
                {
                  "value": "no",
                  "displayValue": "Nein"
                },
                {
                  "value": "yes",
                  "displayValue": "Ja"
                }
              ],
              "defaultValue": "no",
              "help": "Eine Pflichtregel zählt zur Schwelle und muss immer erfüllt sein."
            },
            "isUnique": false
          }
        ],
        "newRowButtonText": "Regel hinzufügen",
        "help": "2 bis 20 Zeilen. Bei einer Sequenz gilt die Reihenfolge der Tabelle. Identische Namen sonst nur mit verschiedenen Gleichheitswerten am selben Pfad."
      }
    ],
    "enablingConditions": [
      {
        "paramName": "source",
        "paramValue": "advanced",
        "type": "EQUALS"
      }
    ]
  },
  {
    "type": "GROUP",
    "name": "demoGroup",
    "displayName": "Website-Demo",
    "groupStyle": "ZIPPY_OPEN",
    "subParams": [
      {
        "type": "LABEL",
        "name": "demoIntro",
        "displayName": "Zwei verschiedene Aktionen genügen. Für die Demo einen benutzerdefinierten Ereignistrigger mit Regex ^sl_demo_(case|insight|cta|reset)$ anlegen."
      },
      {
        "type": "LABEL",
        "name": "demoOne",
        "displayName": "1 · sl_demo_case"
      },
      {
        "type": "LABEL",
        "name": "demoTwo",
        "displayName": "2 · sl_demo_insight mit read_percent ≥ 75"
      },
      {
        "type": "LABEL",
        "name": "demoThree",
        "displayName": "3 · sl_demo_cta mit target gleich contact"
      },
      {
        "type": "LABEL",
        "name": "demoReset",
        "displayName": "Ein Push mit sl_demo_reset löscht den Teststand bei unverändertem Reset-Feld."
      }
    ],
    "enablingConditions": [
      {
        "paramName": "source",
        "paramValue": "demo",
        "type": "EQUALS"
      }
    ]
  },
  {
    "type": "GROUP",
    "name": "scopeGroup",
    "displayName": "Zeitfenster und Speicher",
    "groupStyle": "ZIPPY_OPEN",
    "subParams": [
      {
        "type": "SELECT",
        "name": "scope",
        "displayName": "Wo zählen die Treffer?",
        "simpleValueType": true,
        "macrosInSelect": false,
        "selectItems": [
          {
            "value": "page",
            "displayValue": "Aktuelle Seite · nur im Arbeitsspeicher"
          },
          {
            "value": "cookie",
            "displayValue": "Seitenübergreifend · First-Party-Cookie (HTTPS)"
          }
        ],
        "defaultValue": "page",
        "help": "Cookie-Modus gilt für diesen Host, auch über Tabs hinweg. Pro Tag einen separaten Speicherplatz reservieren."
      },
      {
        "type": "TEXT",
        "name": "cmp",
        "displayName": "Analytics-Freigabe aus der CMP",
        "simpleValueType": true,
        "valueHint": "CMP-Variable auswählen",
        "help": "Eine GTM-Variable mit true oder granted nur bei expliziter Freigabe. Zusätzlich prüft das Template analytics_storage. Kein statisches true eintragen.",
        "enablingConditions": [
          {
            "paramName": "scope",
            "paramValue": "cookie",
            "type": "EQUALS"
          }
        ],
        "valueValidators": [
          {
            "type": "NON_EMPTY"
          }
        ]
      },
      {
        "type": "TEXT",
        "name": "minutes",
        "displayName": "Zeitfenster in Minuten",
        "simpleValueType": true,
        "defaultValue": "30",
        "help": "1 bis 1440. Start beim ersten zählenden Treffer. Weitere Treffer verlängern das Fenster nicht. Höchstens eine Qualifikation pro Fenster.",
        "valueValidators": [
          {
            "type": "NON_EMPTY"
          },
          {
            "type": "REGEX",
            "args": [
              "^([1-9][0-9]{0,2}|1[0-3][0-9]{2}|14[0-3][0-9]|1440)$"
            ],
            "errorMessage": "Ganze Zahl von 1 bis 1440 eingeben."
          }
        ]
      },
      {
        "type": "SELECT",
        "name": "slot",
        "displayName": "Speicherplatz",
        "simpleValueType": true,
        "macrosInSelect": false,
        "selectItems": [
          {
            "value": "1",
            "displayValue": "1 · sl_eng_1"
          },
          {
            "value": "2",
            "displayValue": "2 · sl_eng_2"
          },
          {
            "value": "3",
            "displayValue": "3 · sl_eng_3"
          },
          {
            "value": "4",
            "displayValue": "4 · sl_eng_4"
          },
          {
            "value": "5",
            "displayValue": "5 · sl_eng_5"
          }
        ],
        "defaultValue": "1",
        "help": "Eigener Platz pro Tag und Host. Im Seitenmodus wird kein Cookie gesetzt."
      },
      {
        "type": "TEXT",
        "name": "profile",
        "displayName": "Profil-ID",
        "simpleValueType": true,
        "defaultValue": "website_v1",
        "help": "Statischer Name der Definition, z. B. b2b_v1. Keine Nutzerkennung. Bei fachlichen Änderungen versionieren.",
        "valueValidators": [
          {
            "type": "NON_EMPTY"
          },
          {
            "type": "REGEX",
            "args": [
              "^[A-Za-z][A-Za-z0-9_-]{0,31}$"
            ],
            "errorMessage": "Mit Buchstabe beginnen. Max. 32 Zeichen, Buchstaben, Ziffern, _ oder -."
          }
        ]
      }
    ]
  },
  {
    "type": "GROUP",
    "name": "outputGroup",
    "displayName": "Was passiert bei Qualifikation?",
    "groupStyle": "ZIPPY_OPEN",
    "subParams": [
      {
        "type": "SELECT",
        "name": "output",
        "displayName": "Ausgabe",
        "simpleValueType": true,
        "macrosInSelect": false,
        "selectItems": [
          {
            "value": "push",
            "displayValue": "Status speichern und Data-Layer-Event auslösen"
          },
          {
            "value": "store",
            "displayValue": "Nur Status speichern · erfordert Cookie-Modus"
          }
        ],
        "defaultValue": "push",
        "help": "Im Seitenmodus bleibt der Status im Template. Bei „Nur Status“ muss der Cookie-Modus aktiv sein."
      },
      {
        "type": "TEXT",
        "name": "signal",
        "displayName": "Neues Data-Layer-Event",
        "simpleValueType": true,
        "defaultValue": "sl_engaged",
        "help": "Separaten Namen verwenden. Ausgehende Tags gezielt auf dieses Ereignis triggern.",
        "enablingConditions": [
          {
            "paramName": "output",
            "paramValue": "push",
            "type": "EQUALS"
          }
        ],
        "valueValidators": [
          {
            "type": "NON_EMPTY"
          },
          {
            "type": "REGEX",
            "args": [
              "^[A-Za-z][A-Za-z0-9_]{0,39}$"
            ],
            "errorMessage": "Mit Buchstabe beginnen, maximal 40 Zeichen."
          }
        ]
      },
      {
        "type": "TEXT",
        "name": "reset",
        "displayName": "Reset-Event (optional)",
        "simpleValueType": true,
        "defaultValue": "sl_demo_reset",
        "help": "Zurücksetzen nur mit passendem Trigger. Feld leeren, wenn nicht benötigt. Für mehrere Profile eigene Namen verwenden."
      },
      {
        "type": "CHECKBOX",
        "name": "debug",
        "displayName": "Diagnose",
        "checkboxText": "Fortschritt in der Preview-Konsole anzeigen",
        "simpleValueType": true,
        "defaultValue": false,
        "help": "Keine Parameterwerte oder Nutzerkennungen. Fehler werden in der Vorschau auch ohne diese Option geloggt."
      }
    ]
  },
  {
    "type": "LABEL",
    "name": "consentNote",
    "displayName": "Voraussetzung für beide Modi ist ein korrekt initialisierter Consent Mode mit analytics_storage. Unset gilt in GTM als granted. Pro Eingabe-Event genau einmal feuern."
  }
]


___SANDBOXED_JS_FOR_WEB_TEMPLATE___

// SIGNAL LOOP | Engagement Builder · Web · 1.0.0-rc.1
// One invocation per incoming GTM event. No polling and no dataLayer patch.
const dl = require('copyFromDataLayer');
const fromWindow = require('copyFromWindow');
const createQueue = require('createQueue');
const storage = require('templateStorage');
const readCookie = require('getCookieValues');
const writeCookie = require('setCookie');
const consent = require('isConsentGranted');
const listen = require('addConsentListener');
const clock = require('getTimestampMillis');
const type = require('getType');
const str = require('makeString');
const num = require('makeNumber');
const math = require('Math');
const json = require('JSON');
const keysOf = require('Object');
const base64 = require('toBase64');
const log = require('logToConsole');

const scope = data.scope || 'page';
const persistent = scope === 'cookie';
const slot = str(data.slot || '1');
const key = 'sl_eng_' + slot;
const label = 'SL Engagement / ' + slot;
const source = data.source || 'simple';
const output = data.output || 'push';
const mode = source === 'advanced' ? (data.mode || 'all') :
  (source === 'demo' ? 'any' : 'all');
const limit = integer(data.minutes, 30, 1, 1440);
const duration = limit * 60000;
const id = clean(data.profile);
const signal = clean(data.signal);
const reset = clean(data.reset);
const debug = data.debug === true;
const enabled = data.cmp === true || data.cmp === 'granted' || data.cmp === 'true';

function info(reason, count) {
  if (debug) log(label, reason, count === undefined ? '' : count);
}
function ok(reason) {
  if (reason) info(reason);
  data.gtmOnSuccess();
}
function bad(reason) {
  log(label, reason);
  data.gtmOnFailure();
}
function clean(v) {
  const t = type(v);
  if (t === 'string' || t === 'boolean' || t === 'number') return str(v).trim();
  return '';
}
function integer(v, fallback, low, high) {
  const s = clean(v);
  if (s === '') return fallback;
  if (!s.match('^[0-9]+$')) return 0;
  const n = num(s);
  return n >= low && n <= high ? n : 0;
}
function decimal(s) {
  return !!s.match('^-?[0-9]+([.][0-9]+)?$') && s.length <= 30;
}
function eventName(s) {
  return !!s.match('^[a-zA-Z0-9_][a-zA-Z0-9_.:-]{0,99}$') && s.indexOf('gtm.') !== 0;
}
function cookieOptions(seconds) {
  return {path: '/', secure: true, samesite: 'Lax', 'max-age': seconds};
}
function erase() {
  storage.removeItem(key);
  storage.removeItem(key + '_last');
  storage.removeItem(key + '_cfg');
  if (persistent) writeCookie(key, '', cookieOptions(0), false);
}
function atPath(obj, path) {
  const parts = path.split('.');
  let cur = obj;
  for (let p = 0; p < parts.length; p++) {
    const k = parts[p];
    if (type(cur) === 'array') {
      if (!k.match('^(0|[1-9][0-9]*)$') || num(k) >= cur.length) return undefined;
      cur = cur[num(k)];
    } else {
      if (type(cur) !== 'object' || keysOf.keys(cur).indexOf(k) < 0) return undefined;
      cur = cur[k];
    }
  }
  return cur;
}
function sameMessage(item, name, uid) {
  return type(item) === 'object' && item.event === name &&
    item['gtm.uniqueEventId'] === uid;
}
function currentPush(name, uid) {
  const list = fromWindow('dataLayer');
  if (type(list) !== 'array') return undefined;
  let found;
  for (let j = list.length - 1; j >= 0; j--) {
    let candidate = list[j];
    // Some GTM template pushes appear as a single-property wrapper.
    if (type(candidate) === 'object' && candidate.event === undefined &&
        candidate['gtm.uniqueEventId'] === undefined) {
      const fields = keysOf.keys(candidate);
      if (fields.length === 1) candidate = candidate[fields[0]];
    }
    if (sameMessage(candidate, name, uid)) {
      if (found) return undefined;
      found = candidate;
    }
  }
  return found;
}
function accepts(rule, msg) {
  if (!rule.path) return true;
  if (!msg) return false;
  const actual = atPath(msg, rule.path);
  const t = type(actual);
  if (t !== 'string' && t !== 'number' && t !== 'boolean') return false;
  const value = str(actual);
  const wanted = rule.value;
  if (rule.op === 'exists') return value.trim() !== '';
  if (rule.op === 'eq') return value === wanted;
  if (rule.op === 'neq') return value !== wanted;
  if (rule.op === 'contains') return value.indexOf(wanted) >= 0;
  if (rule.op === 'starts') return value.indexOf(wanted) === 0;
  if (rule.op === 'in') {
    const options = wanted.split('|');
    for (let o = 0; o < options.length; o++) {
      if (options[o].trim() === value) return true;
    }
    return false;
  }
  if (!decimal(value)) return false;
  if (rule.op === 'gte') return num(value) >= num(wanted);
  if (rule.op === 'lte') return num(value) <= num(wanted);
  return false;
}
// Compact configuration checksum, never calculated from a visitor's input.
function configCode(config) {
  const serialized = json.stringify(config);
  const cache = storage.getItem(key + '_cfg');
  if (cache && cache.serialized === serialized) return cache.code;
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=';
  const encoded = base64(serialized);
  let n = 23;
  for (let i = 0; i < encoded.length; i++) {
    n = (n * 67 + alphabet.indexOf(encoded.charAt(i)) + 1) % 2147483647;
  }
  storage.setItem(key + '_cfg', {serialized:serialized, code:str(n)});
  return str(n);
}
function summary(counts, rules, threshold) {
  let total = 0;
  let missing = false;
  for (let i = 0; i < rules.length; i++) {
    if (counts[i] === rules[i].min) total++;
    else if (rules[i].must) missing = true;
  }
  return {total: total, done: total >= threshold && !missing};
}
function decode(raw, code, now, rules, threshold) {
  if (type(raw) !== 'string' || raw.length > 200) return undefined;
  const parts = raw.split('.');
  if (parts.length !== rules.length + 4 || parts[1] !== id || parts[2] !== code ||
      !parts[3].match('^[0-9]{1,14}$')) return undefined;
  const start = num(parts[3]);
  if (start > now || now - start >= duration) return undefined;
  const counts = [];
  let open = false;
  for (let i = 0; i < rules.length; i++) {
    if (!parts[i + 4].match('^[0-9]{1,2}$')) return undefined;
    const c = num(parts[i + 4]);
    if (c > rules[i].min || (mode === 'sequence' && open && c > 0)) return undefined;
    if (c < rules[i].min) open = true;
    counts.push(c);
  }
  const done = summary(counts, rules, threshold).done;
  if (parts[0] !== (done ? '1' : '0')) return undefined;
  return {start: start, counts: counts, done: done};
}

if (['1','2','3','4','5'].indexOf(slot) < 0 ||
    ['page','cookie'].indexOf(scope) < 0 || ['push','store'].indexOf(output) < 0 ||
    ['simple','advanced','demo'].indexOf(source) < 0 ||
    ['any','all','sequence'].indexOf(mode) < 0 || !limit ||
    !id.match('^[a-zA-Z][a-zA-Z0-9_-]{0,31}$')) return bad('Konfiguration, Profil oder Zeitfenster prüfen.');
if (output === 'store' && !persistent) return bad('Nur speichern erfordert den Cookie-Modus.');
if (output === 'push' && !signal.match('^[a-zA-Z][a-zA-Z0-9_]{0,39}$')) return bad('Ausgabe-Event prüfen.');
if (reset && (!eventName(reset) || (output === 'push' && reset === signal))) return bad('Reset-Event prüfen.');

if (!consent('analytics_storage') || (persistent && !enabled)) {
  storage.removeItem(key);
  storage.removeItem(key + '_last');
  storage.removeItem(key + '_cfg');
  return ok('Keine Freigabe. Kein Zugriff auf Event oder Cookie.');
}
const name = dl('event');
if (!name || (output === 'push' && name === signal)) return ok();
if (reset && name === reset) {
  erase();
  return ok('Profil zurückgesetzt.');
}
let rows = data.rules;
if (source === 'simple') {
  rows = [{eventName: data.first}, {eventName: data.second}];
} else if (source === 'demo') {
  rows = [
    {eventName:'sl_demo_case'},
    {eventName:'sl_demo_insight', path:'read_percent', op:'gte', value:'75'},
    {eventName:'sl_demo_cta', path:'target', op:'eq', value:'contact'}
  ];
}
if (type(rows) !== 'array' || rows.length < 2 || rows.length > 20) return bad('2 bis 20 Regeln eintragen.');
const threshold = mode === 'any' ? (source === 'demo' ? 2 : integer(data.threshold, 2, 2, rows.length)) : rows.length;
if (!threshold) return bad('Schwelle muss zwischen 2 und der Regelanzahl liegen.');
const rules = [];
let relevant = false;
let filtered = false;
let mandatory = 0;
for (let i = 0; i < rows.length; i++) {
  const row = rows[i];
  if (type(row) !== 'object') return bad('Unlesbare Regel.');
  const event = clean(row.eventName);
  const path = clean(row.path);
  const op = row.op || 'eq';
  const value = clean(row.value);
  const min = integer(row.min, 1, 1, 99);
  const must = mode === 'any' && row.must === 'yes';
  if (!eventName(event) || (output === 'push' && event === signal) || event === reset ||
      !min || ['eq','neq','starts','contains','in','gte','lte','exists'].indexOf(op) < 0 ||
      (row.must && row.must !== 'no' && row.must !== 'yes')) return bad('Event, Operator oder Anzahl in Zeile ' + (i + 1) + ' prüfen.');
  if (path) {
    const segments = path.split('.');
    if (segments.length > 12 || path.length > 128 || !path.match('^[a-zA-Z0-9_-]+([.][a-zA-Z0-9_-]+)*$') ||
        segments.indexOf('__proto__') >= 0 || segments.indexOf('constructor') >= 0 || segments.indexOf('prototype') >= 0 ||
        (op !== 'exists' && !value) || (op === 'exists' && value) || value.length > 200 ||
        ((op === 'gte' || op === 'lte') && !decimal(value))) return bad('Parameterpfad oder Wert in Zeile ' + (i + 1) + ' prüfen.');
    if (op === 'in' && value.split('|').some(v => !v.trim())) return bad('Leerer Eintrag in Werteliste.');
  } else if (value || op !== 'eq') return bad('Ohne Parameter den Wert leer lassen und ist gleich wählen.');
  for (let j = 0; j < rules.length; j++) {
    const prev = rules[j];
    if (event === prev.event && mode !== 'sequence' &&
        (!path || prev.path !== path || op !== 'eq' || prev.op !== 'eq' || value === prev.value)) {
      return bad('Gleiche Events brauchen verschiedene Gleichheitswerte am selben Pfad oder eine Sequenz.');
    }
  }
  if (must) mandatory++;
  if (name === event) {
    relevant = true;
    if (path) filtered = true;
  }
  rules.push({event:event, path:path, op:op, value:value, min:min, must:must});
}
if (!relevant) return ok();
const uid = dl('gtm.uniqueEventId');
if ((type(uid) !== 'number' && type(uid) !== 'string') || !clean(uid)) return ok('Keine GTM-Event-ID.');
if (storage.getItem(key + '_last') === uid) return ok('Bereits verarbeitet.');
const watchKey = key + '_watch_' + scope;
if (!storage.getItem(watchKey)) {
  listen('analytics_storage', (kind, granted) => {
    if (!granted) erase();
  });
  storage.setItem(watchKey, true);
}
const now = clock();
const signatureRows = rules.map(r => [r.event, r.path, r.op, r.value, r.min, r.must]);
const code = configCode([1, id, scope, limit, output, signal, reset, mode, threshold, signatureRows]);
let raw;
if (persistent) {
  const values = readCookie(key, false);
  if (type(values) !== 'array' || values.length > 1) return bad('Cookie nicht eindeutig lesbar.');
  raw = values[0];
} else raw = storage.getItem(key);
const previous = decode(raw, code, now, rules, threshold);
if (previous && previous.done) return ok('Bereits qualifiziert.');
const counts = previous ? previous.counts : rules.map(r => 0);
const start = previous ? previous.start : now;
let message;
if (filtered) {
  message = currentPush(name, uid);
  if (!message) return ok('Kein eindeutiger Push mit dieser Event-ID.');
}
let index = -1;
for (let i = 0; i < rules.length && index < 0; i++) {
  const rule = rules[i];
  if (counts[i] < rule.min) {
    if (rule.event === name && accepts(rule, message)) index = i;
    else if (mode === 'sequence') return ok('Anderer Schritt erwartet.');
  }
}
if (index < 0) return ok('Keine offene Regel getroffen.');
counts[index] = counts[index] + 1;
const result = summary(counts, rules, threshold);
const state = (result.done ? '1.' : '0.') + id + '.' + code + '.' + start + '.' + counts.join('.');
if (persistent) {
  const seconds = math.ceil((duration - (now - start)) / 1000);
  writeCookie(key, state, cookieOptions(seconds), false);
  const check = readCookie(key, false);
  if (type(check) !== 'array' || check.length !== 1 || check[0] !== state) {
    return bad('Cookie nicht gespeichert. HTTPS, Consent und Browser prüfen.');
  }
} else storage.setItem(key, state);
storage.setItem(key + '_last', uid);
info(result.done ? 'Qualifiziert' : 'Zwischenstand', counts.join(' / '));
if (result.done && output === 'push') {
  const push = createQueue('dataLayer');
  push({
    event: signal,
    sl_engagement: {
      profile: id,
      qualified: true,
      mode: mode,
      matched: result.total,
      required: math.max(threshold, mandatory),
      total: rules.length,
      last_rule: index + 1,
      elapsed_ms: now - start,
      window_minutes: limit,
      scope: scope
    }
  });
}
return ok();


___WEB_PERMISSIONS___

[
  {
    "instance": {
      "key": {
        "publicId": "read_data_layer",
        "versionId": "1"
      },
      "param": [
        {
          "key": "allowedKeys",
          "value": {
            "type": 1,
            "string": "specific"
          }
        },
        {
          "key": "keyPatterns",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 1,
                "string": "event"
              },
              {
                "type": 1,
                "string": "gtm.uniqueEventId"
              }
            ]
          }
        }
      ]
    },
    "isRequired": true,
    "clientAnnotations": {
      "isEditedByUser": true
    }
  },
  {
    "instance": {
      "key": {
        "publicId": "access_globals",
        "versionId": "1"
      },
      "param": [
        {
          "key": "keys",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "key"
                  },
                  {
                    "type": 1,
                    "string": "read"
                  },
                  {
                    "type": 1,
                    "string": "write"
                  },
                  {
                    "type": 1,
                    "string": "execute"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "dataLayer"
                  },
                  {
                    "type": 8,
                    "boolean": true
                  },
                  {
                    "type": 8,
                    "boolean": true
                  },
                  {
                    "type": 8,
                    "boolean": false
                  }
                ]
              }
            ]
          }
        }
      ]
    },
    "isRequired": true,
    "clientAnnotations": {
      "isEditedByUser": true
    }
  },
  {
    "instance": {
      "key": {
        "publicId": "access_template_storage",
        "versionId": "1"
      },
      "param": []
    },
    "isRequired": true
  },
  {
    "instance": {
      "key": {
        "publicId": "access_consent",
        "versionId": "1"
      },
      "param": [
        {
          "key": "consentTypes",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "consentType"
                  },
                  {
                    "type": 1,
                    "string": "read"
                  },
                  {
                    "type": 1,
                    "string": "write"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "analytics_storage"
                  },
                  {
                    "type": 8,
                    "boolean": true
                  },
                  {
                    "type": 8,
                    "boolean": false
                  }
                ]
              }
            ]
          }
        }
      ]
    },
    "isRequired": true,
    "clientAnnotations": {
      "isEditedByUser": true
    }
  },
  {
    "instance": {
      "key": {
        "publicId": "get_cookies",
        "versionId": "1"
      },
      "param": [
        {
          "key": "cookieAccess",
          "value": {
            "type": 1,
            "string": "specific"
          }
        },
        {
          "key": "cookieNames",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 1,
                "string": "sl_eng_1"
              },
              {
                "type": 1,
                "string": "sl_eng_2"
              },
              {
                "type": 1,
                "string": "sl_eng_3"
              },
              {
                "type": 1,
                "string": "sl_eng_4"
              },
              {
                "type": 1,
                "string": "sl_eng_5"
              }
            ]
          }
        }
      ]
    },
    "isRequired": true,
    "clientAnnotations": {
      "isEditedByUser": true
    }
  },
  {
    "instance": {
      "key": {
        "publicId": "set_cookies",
        "versionId": "1"
      },
      "param": [
        {
          "key": "allowedCookies",
          "value": {
            "type": 2,
            "listItem": [
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "name"
                  },
                  {
                    "type": 1,
                    "string": "domain"
                  },
                  {
                    "type": 1,
                    "string": "path"
                  },
                  {
                    "type": 1,
                    "string": "secure"
                  },
                  {
                    "type": 1,
                    "string": "session"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "sl_eng_1"
                  },
                  {
                    "type": 1,
                    "string": "*"
                  },
                  {
                    "type": 1,
                    "string": "/"
                  },
                  {
                    "type": 1,
                    "string": "any"
                  },
                  {
                    "type": 1,
                    "string": "any"
                  }
                ]
              },
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "name"
                  },
                  {
                    "type": 1,
                    "string": "domain"
                  },
                  {
                    "type": 1,
                    "string": "path"
                  },
                  {
                    "type": 1,
                    "string": "secure"
                  },
                  {
                    "type": 1,
                    "string": "session"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "sl_eng_2"
                  },
                  {
                    "type": 1,
                    "string": "*"
                  },
                  {
                    "type": 1,
                    "string": "/"
                  },
                  {
                    "type": 1,
                    "string": "any"
                  },
                  {
                    "type": 1,
                    "string": "any"
                  }
                ]
              },
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "name"
                  },
                  {
                    "type": 1,
                    "string": "domain"
                  },
                  {
                    "type": 1,
                    "string": "path"
                  },
                  {
                    "type": 1,
                    "string": "secure"
                  },
                  {
                    "type": 1,
                    "string": "session"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "sl_eng_3"
                  },
                  {
                    "type": 1,
                    "string": "*"
                  },
                  {
                    "type": 1,
                    "string": "/"
                  },
                  {
                    "type": 1,
                    "string": "any"
                  },
                  {
                    "type": 1,
                    "string": "any"
                  }
                ]
              },
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "name"
                  },
                  {
                    "type": 1,
                    "string": "domain"
                  },
                  {
                    "type": 1,
                    "string": "path"
                  },
                  {
                    "type": 1,
                    "string": "secure"
                  },
                  {
                    "type": 1,
                    "string": "session"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "sl_eng_4"
                  },
                  {
                    "type": 1,
                    "string": "*"
                  },
                  {
                    "type": 1,
                    "string": "/"
                  },
                  {
                    "type": 1,
                    "string": "any"
                  },
                  {
                    "type": 1,
                    "string": "any"
                  }
                ]
              },
              {
                "type": 3,
                "mapKey": [
                  {
                    "type": 1,
                    "string": "name"
                  },
                  {
                    "type": 1,
                    "string": "domain"
                  },
                  {
                    "type": 1,
                    "string": "path"
                  },
                  {
                    "type": 1,
                    "string": "secure"
                  },
                  {
                    "type": 1,
                    "string": "session"
                  }
                ],
                "mapValue": [
                  {
                    "type": 1,
                    "string": "sl_eng_5"
                  },
                  {
                    "type": 1,
                    "string": "*"
                  },
                  {
                    "type": 1,
                    "string": "/"
                  },
                  {
                    "type": 1,
                    "string": "any"
                  },
                  {
                    "type": 1,
                    "string": "any"
                  }
                ]
              }
            ]
          }
        }
      ]
    },
    "isRequired": true,
    "clientAnnotations": {
      "isEditedByUser": true
    }
  },
  {
    "instance": {
      "key": {
        "publicId": "logging",
        "versionId": "1"
      },
      "param": [
        {
          "key": "environments",
          "value": {
            "type": 1,
            "string": "debug"
          }
        }
      ]
    },
    "isRequired": true,
    "clientAnnotations": {
      "isEditedByUser": true
    }
  }
]


___TESTS___

scenarios:
- name: Schnellstart in umgekehrter Reihenfolge
  code: |-
    cfg.source = 'simple';
    cfg.first = 'a';
    cfg.second = 'b';
    send({event:'b'});
    send({event:'b'});
    assertThat(pushed.length).isEqualTo(0);
    send({event:'a'});
    assertThat(pushed.length).isEqualTo(1);
    assertThat(pushed[0].event).isEqualTo('sl_engaged');
- name: Ein Treffer pro Regel und nur eine Ausgabe
  code: |-
    send({event:'sl_demo_case'});
    send({event:'sl_demo_case'});
    send({event:'sl_demo_insight', read_percent:74});
    assertThat(pushed.length).isEqualTo(0);
    send({event:'sl_demo_insight', read_percent:75});
    send({event:'sl_demo_cta', target:'contact'});
    assertThat(pushed.length).isEqualTo(1);
    assertThat(pushed[0].sl_engagement.matched).isEqualTo(2);
- name: Kein Wert aus früherem Push
  code: |-
    send({event:'other', target:'contact'});
    send({event:'sl_demo_case'});
    send({event:'sl_demo_cta'});
    assertThat(pushed.length).isEqualTo(0);
    send({event:'sl_demo_cta', target:'contact'});
    assertThat(pushed.length).isEqualTo(1);
- name: Keine Daten bei verweigerter Einwilligung
  code: |-
    allowed = false;
    send({event:'sl_demo_case'});
    assertApi('copyFromDataLayer').wasNotCalled();
    assertApi('getCookieValues').wasNotCalled();
    assertApi('setCookie').wasNotCalled();
    assertApi('createQueue').wasNotCalled();
- name: Zeitfenster endet nach 30 Minuten
  code: |-
    send({event:'sl_demo_case'});
    time = time + 1800000;
    send({event:'sl_demo_cta', target:'contact'});
    assertThat(pushed.length).isEqualTo(0);
- name: Pflicht und zwei Treffer
  code: |-
    cfg.source = 'advanced';
    cfg.mode = 'any';
    cfg.threshold = '2';
    cfg.rules = [{eventName:'a'}, {eventName:'b'}, {eventName:'c',must:'yes',min:'2'}];
    send({event:'b'});
    send({event:'a'});
    send({event:'c'});
    assertThat(pushed.length).isEqualTo(0);
    send({event:'c'});
    assertThat(pushed.length).isEqualTo(1);
- name: Sequenz ignoriert zu frühe Schritte
  code: |-
    cfg.source = 'advanced';
    cfg.mode = 'sequence';
    cfg.rules = [{eventName:'a'}, {eventName:'b'}];
    send({event:'b'});
    send({event:'a'});
    assertThat(pushed.length).isEqualTo(0);
    send({event:'b'});
    assertThat(pushed.length).isEqualTo(1);
- name: Reset entfernt Teilfortschritt
  code: |-
    send({event:'sl_demo_case'});
    send({event:'sl_demo_reset'});
    send({event:'sl_demo_cta',target:'contact'});
    assertThat(pushed.length).isEqualTo(0);
- name: Cookie ohne Ausgabe-Event
  code: |-
    cfg.scope = 'cookie';
    cfg.cmp = 'granted';
    cfg.output = 'store';
    send({event:'sl_demo_case'});
    send({event:'sl_demo_cta',target:'contact'});
    assertThat(saved.slice(0,2)).isEqualTo('1.');
    assertApi('createQueue').wasNotCalled();
- name: Fehlende CMP-Freigabe sperrt Cookie-Modus
  code: |-
    cfg.scope = 'cookie';
    send({event:'sl_demo_case'});
    assertApi('getCookieValues').wasNotCalled();
    assertApi('setCookie').wasNotCalled();
setup: |-
  const cfg = {source:'demo', scope:'page', slot:'1', profile:'preview', minutes:'30', signal:'sl_engaged', reset:'sl_demo_reset', output:'push'};
  const memory = {};
  const events = [];
  const pushed = [];
  let allowed = true;
  let time = 1700000000000;
  let eventId = 0;
  let current;
  let saved = '';
  mockObject('templateStorage', {
    getItem: k => memory[k],
    setItem: (k, x) => { memory[k] = x; },
    removeItem: k => { memory[k] = undefined; }
  });
  mock('isConsentGranted', k => allowed);
  mock('addConsentListener', (k, fn) => {});
  mock('getTimestampMillis', () => time);
  mock('copyFromDataLayer', k => current[k]);
  mock('copyFromWindow', k => events);
  mock('createQueue', k => obj => { pushed.push(obj); });
  mock('getCookieValues', k => saved ? [saved] : []);
  mock('setCookie', (k, val, opt) => { saved = val; });
  const send = obj => {
    eventId = eventId + 1;
    obj['gtm.uniqueEventId'] = eventId;
    current = obj;
    events.push(obj);
    runCode(cfg);
  };


___NOTES___

SIGNAL LOOP | Jan Kaltwasser | Web | 1.0.0-rc.1
