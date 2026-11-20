---
name: telegram-bridge
description: Pont bidireccional amb Telegram per avisar l'usuari, preguntar-li decisions i rebre ordres mentre es treballa, des de qualsevol projecte. Usa-ho quan hagis de deixar feina corrent sola, quan t'encallis en una decisió que depèn de l'usuari, o quan l'usuari digui "avisa'm per Telegram", "pregunta-m'ho", "deixa-ho treballant" o vulgui donar ordres des del mòbil.
---

# Pont Telegram (tgb)

CLI d'un sol fitxer, sense dependències. Ordre: `tgb`.

L'usuari pot estar fora de la sessió. Serveix per (1) avisar-lo, (2) preguntar-li i esperar
resposta, (3) llegir les ordres que hagi escrit mentrestant.

## Quan usar-ho

- **Decisió que depèn de l'usuari** (esborrar dades, tocar producció, triar entre opcions) → `tgb ask`.
- **Feina llarga** on l'usuari se'n va → `tgb status` abans i `tgb done` en acabar.
- **Ordres sobre la marxa** → `tgb check` als punts de control (després de cada fase).
- Mai per conversa trivial: si l'usuari és aquí, pregunta-li directament.

## Comandes

```bash
tgb status "compilant el tema"        # estat que acompanya cada avís
tgb send "text"                       # avís ràpid
tgb ask "pregunta?" -o "sí|no"        # botons + espera. Imprimeix la resposta. Exit 2 = timeout
tgb ask "pregunta?" -t 1800           # espera 30 min
tgb check                             # ordres noves. Exit 3 = cap
tgb done "fet"                        # acabament + neteja d'estat
tgb send --file /ruta/x.pdf "aquí"    # envia fitxer
tgb doctor                            # si alguna cosa no respon
```

Codis de sortida: 0 fet · 1 error · 2 sense resposta · 3 cap ordre nova.

## Patró recomanat

```bash
tgb status "auditoria de la web"
tgb send "Començo l'auditoria. Et vaig dient."
# ... feina ...
if ! tgb check; then :; fi          # recull ordres noves (exit 3 = cap)
tgb ask "He trobat 3 accions que toquen producció. Aplico?" -o "aplica|espera"
# segons la resposta:
tgb done "auditoria feta: 3 fitxers, informe a docs/"
```

## Regles

1. **No bloquegis sense avisar**: si fas `ask`, digues abans què estàs fent i què esperes.
2. **Timeouts curts en tasques interactives** (300-900 s) i llargs (1800+) quan l'usuari dorm o és fora.
3. **Mai posar secrets al missatge**: ni tokens, ni contrasenyes, ni dades de clients.
4. Si `tgb` no existeix o falla, continua la feina i comenta-ho al final; no aturis la sessió per això.

## Integració amb Claude Code

`tgb hooks install` (una vegada) afegeix avisos automàtics a `Stop`, `Notification` i
`PermissionRequest`, respectant els hooks existents. Es retira amb `tgb hooks remove`.

## Si no està configurat

`tgb doctor` diu què falta. La configuració es fa amb `tgb setup` (la fa l'usuari, no tu:
necessita el token de @BotFather i escriure al bot). No demanis mai el token per xat.
