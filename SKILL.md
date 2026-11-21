---
name: telegram-bridge
description: Pont bidireccional amb Telegram per avisar l'usuari, preguntar-li decisions i rebre ordres mentre es treballa, amb diversos projectes alhora. Usa-ho quan hagis de deixar feina corrent sola, quan t'encallis en una decisió que depèn de l'usuari, quan l'usuari digui "avisa'm per Telegram", "pregunta-m'ho", "deixa-ho treballant" o vulgui donar ordres des del mòbil.
---

# Pont Telegram (tgb 2.0)

CLI d'un sol fitxer, sense dependències. Ordre: `tgb`.

Cada projecte té el seu propi cursor: les ordres que arriben per Telegram van al projecte que
correspon i no es barregen amb les d'altres projectes oberts alhora.

## Quan usar-ho

- **Decisió que depèn de l'usuari** (esborrar dades, tocar producció, triar entre opcions) → `tgb ask`.
- **Feina llarga** on l'usuari se'n va → `tgb status` abans i `tgb done` en acabar.
- **Ordres sobre la marxa** → `tgb check` als punts de control (després de cada fase).
- Mai per conversa trivial: si l'usuari és aquí, pregunta-li directament.

## Comandes

```bash
tgb init                              # marca el projecte (.tgb/ + .gitignore), un cop per repo
tgb status "compilant el tema"        # estat que acompanya cada avís
tgb send "text"                       # avís ràpid
tgb ask "pregunta?" -o "sí|no"        # botons + espera. Imprimeix la resposta. Exit 2 = timeout
tgb check                             # ordres noves per a aquest projecte. Exit 3 = cap
tgb done "fet"                        # acabament + neteja d'estat
printf 'a\nb' | tgb send -             # text amb salts de línia (mai escapar \\n a l'argument)
tgb doctor                            # si alguna cosa no respon
```

Codis de sortida: 0 fet · 1 error · 2 sense resposta · 3 cap ordre nova.

## Enrutament (important amb molts projectes)

- L'usuari **respon** a un avís teu → arriba al teu projecte.
- L'usuari escriu **`#sbb fes X`** → va al projecte `sbb`.
- Missatge sense prefix ni resposta → **general**: el veuen tots els projectes una vegada.

Per això convé que cada projecte tingui `.tgb/config.json` (`tgb init`): així el nom que surt
als avisos i el cursor són estables.

## Patró recomanat

```bash
tgb status "auditoria de la web"
tgb send "Començo l'auditoria."
# ... feina ...
tgb check || true                    # recull ordres (exit 3 = cap)
tgb ask "He trobat 3 accions que toquen producció. Aplico?" -o "aplica|espera"
tgb done "auditoria feta: informe a docs/"
```

## Regles

1. **No bloquegis sense avisar**: si fas `ask`, digues abans què estàs fent i què esperes.
2. **Timeouts curts** en tasques interactives (300-900 s), llargs (1800+) quan l'usuari és fora.
3. **Mai secrets al missatge**: ni tokens, ni contrasenyes, ni dades de clients.
4. Si `tgb` no existeix o falla, continua la feina i comenta-ho al final.

## Recepció automàtica

- `tgb daemon install` → el dimoni arrenca sol amb la sessió (launchd/systemd) i rep sempre.
- `tgb hooks install` → a Claude Code injecta les ordres dins la sessió (PostToolUse) i avisa
  a Stop/Notification/PermissionRequest, respectant els hooks que ja hi hagi.

## Si no està configurat

`tgb doctor` diu què falta. La configuració la fa l'usuari amb `tgb setup` (token de @BotFather).
No demanis mai el token per xat.
