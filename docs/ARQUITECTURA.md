# Arquitectura

## Peces

| Peça | Fitxer | Funció |
|---|---|---|
| CLI | `tgb` | tot el programa: un sol fitxer Python, sense dependències |
| Config | `~/.config/tgb/config.json` (600) | token del bot i xat autoritzat |
| Estat | `~/.local/share/tgb/` | `inbox.jsonl`, cursor de Telegram, `sent.json`, pid i log del dimoni |
| Cursors | `~/.local/share/tgb/projects/<projecte>/state.json` | fins a quin missatge ha llegit cada projecte |
| Projecte | `<repo>/.tgb/config.json` | nom estable del projecte; sempre al `.gitignore` |
| Dimoni | launchd (macOS) / systemd --user (Linux) | fa el polling sempre, hi hagi agent o no |

## Cicle d'un missatge

1. El dimoni fa `getUpdates` (long polling, 25 s) i desa cada update a `inbox.jsonl`.
2. Abans de desar-lo, **l'enruta**:
   - si és resposta a un missatge nostre → projecte que el va enviar (mapa `sent.json`);
   - si comença per `#projecte` → aquell projecte, i es treu el prefix;
   - si no → `general`.
3. L'agent, quan fa `tgb check`, llegeix l'inbox filtrant pel seu projecte i avança **el seu
   cursor**. Cada projecte té el seu, així que dues sessions obertes no es treuen missatges.

## Per què un sol poller

Telegram només permet **un** `getUpdates` alhora: el segon procés rep `409 Conflict`. Per això:

- El dimoni és l'únic que fa polling en règim normal.
- Si no hi ha dimoni, `tgb` agafa un pany de fitxer (`flock`) abans de fer `getUpdates`.
- Si tot i així arriba un `409`, es tracta com a «algú altre ho està fent» i es continua
  llegint l'inbox. Mai és un error fatal.

## Integració amb l'agent

| Agent | Mecanisme |
|---|---|
| Claude Code | hooks: `PostToolUse` injecta les ordres dins la sessió; `Stop`, `Notification` i `PermissionRequest` avisen |
| Qualsevol altre agent | `tgb check` als punts de control (després de cada fase) |
| Scripts / cron | `tgb send` / `tgb done` |

El hook `PostToolUse` retorna `{"decision":"block","reason":"…"}`: Claude Code ho tracta com a
retorn d'eina i el model llegeix l'ordre a la mateixa volta, sense esperar la següent.

## Estat quan el directori no és escribible (sandbox)

Si l'agent corre en un sandbox que no el deixa escriure a `~/.local/share/tgb`:

- l'estat propi (cursor) va a `$TMPDIR/tgb-state-<usuari>`;
- l'inbox del dimoni es llegeix igualment (només lectura), fusionant les dues fonts;
- el polling es desactiva si detecta el dimoni viu, per no provocar el `409`.
