# tgb 2.0 — pont Telegram per a agents

Un sol fitxer de Python (només biblioteca estàndard), sense dependències ni serveis de tercers.
Serveix per a **qualsevol projecte** i **qualsevol agent** que pugui executar ordres de shell:
Claude Code, DSH, Codex, un script, un cron.

Dues coses:

1. **L'agent t'avisa** quan acaba, quan s'encalla o quan té un dubte.
2. **Tu dones ordres des del mòbil** mentre l'agent treballa, amb **diversos projectes alhora**.

---

## Instal·lació

```bash
./install.sh          # CLI a ~/tools/tgb + enllaç ~/.local/bin/tgb + skill
tgb setup             # token de @BotFather + detecció automàtica del xat
tgb daemon install    # rep missatges sempre (launchd a macOS, systemd a Linux)
tgb doctor
```

---

## Ordres

| Ordre | Què fa |
|---|---|
| `tgb init` | marca el projecte actual (`.tgb/` + línia al `.gitignore`) |
| `tgb send "text"` | avís |
| `tgb ask "pregunta?" -o "sí|no"` | botons + espera; imprimeix la resposta |
| `tgb check` | ordres noves **d'aquest projecte**. Exit 3 si no n'hi ha |
| `tgb status "…"` / `tgb done "…"` | estat que acompanya els avisos / tancament |
| `tgb send --file x.pdf "aquí"` | envia un fitxer |
| `tgb daemon start\|stop\|status\|install\|uninstall` | recepció en segon pla |
| `tgb hooks install\|remove` | hooks de Claude Code |

Codis de sortida: `0` fet · `1` error · `2` sense resposta · `3` cap ordre nova.

---

## Enrutament amb molts projectes

Cada projecte té **el seu cursor**, així que les ordres no es barregen:

| Tu escrius | Va a |
|---|---|
| Resposta a un avís (o botó) | el projecte que va enviar aquell avís |
| `#sbb revisa els preus` | el projecte `sbb` |
| Qualsevol altra cosa | **general** — el veuen tots els projectes una vegada |

Cal que cada repo tingui `tgb init` fet: fixa el nom del projecte i evita que
`.tgb/` acabi al repositori (important en repos públics).

---

## Els tres fluxos

**1. Deixar-lo treballant**

```bash
tgb status "desplegant la web"
tgb done "desplegat i verificat"
```

**2. Preguntar i esperar resposta**

```bash
tgb ask "El desplegament toca producció. Tiro?" -o "sí|espera"
```

**3. Donar ordres mentrestant**

```bash
tgb check || true
```

Amb Claude Code, `tgb hooks install` fa que les ordres **entrin dins la sessió** (hook
`PostToolUse`), sense que l'agent hagi de preguntar. Respecta els hooks existents i fa còpia
de seguretat de `settings.json`.

---

## Diverses màquines

Cada màquina pot tenir el seu bot (credencial pròpia) o compartir-ne un. El xat és el mateix:
els avisos dels dos bots arriben al mateix lloc, i cada màquina només veu el que li envíen.

Si vols separar perfils en una mateixa màquina:

```bash
TGB_CONFIG_DIR=~/.config/tgb-feina TGB_STATE_DIR=~/.local/share/tgb-feina tgb setup
```

---

## Seguretat

- Només s'accepten missatges del xat configurat i de `allow_ids`.
- Token a `~/.config/tgb/config.json` (600). Si es filtra: @BotFather → `/revoke`.
- Cap servei intermedi: les crides van directes a `api.telegram.org`.
- `.tgb/` va al `.gitignore` automàticament.

---

## Repositoris

- `112books/tgb` — aquest codi (públic).
- `112books/tgb-estat` — estat i tasques privades per projecte (privat, opcional).
