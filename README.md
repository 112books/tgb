# tgb — pont Telegram per a agents

Un sol fitxer de Python (només biblioteca estàndard), sense dependències, sense serveis de tercers.
Serveix per a **qualsevol projecte** i **qualsevol agent** que pugui executar ordres de shell:
Claude Code, DSH, Codex, un script, un cron.

Permet dues coses:

1. **L'agent t'avisa** quan acaba, quan s'encalla o quan té un dubte.
2. **Tu dones ordres des del mòbil** mentre l'agent treballa — i l'agent les pot llegir.

---

## Instal·lació

```bash
./install.sh          # copia el CLI a ~/tools/tgb i crea ~/.local/bin/tgb
tgb setup             # token del bot + detecció automàtica del xat
tgb doctor            # comprova que tot respon
```

### Crear el bot (1 minut)

1. Telegram → **@BotFather** → `/newbot` → nom i usuari → et dona un token `123456789:AA...`.
2. `tgb setup` → enganxa el token → obre el bot i envia-li un missatge → el xat es detecta sol.

El token es desa a `~/.config/tgb/config.json` amb permisos `600`. No surt mai al repositori
ni a l'historial de l'agent.

---

## Ordres

| Ordre | Què fa |
|---|---|
| `tgb send "text"` | avís (àlies: `notify`, `say`) |
| `tgb ask "pregunta?" -o "sí|no"` | pregunta amb botons i **espera** la resposta. La imprimeix per stdout |
| `tgb ask "…" -t 1800` | el mateix, amb 30 min d'espera (per defecte 900 s) |
| `tgb check` | llegeix les ordres que t'han escrit. **Exit 3** si no n'hi ha cap |
| `tgb status "compilant"` | fixa l'estat que surt a cada notificació |
| `tgb done "fet"` | avisa que has acabat i neteja l'estat |
| `tgb send --file informe.pdf "aquí tens" ` | envia un fitxer |
| `tgb daemon start|stop|status` | rep missatges en segon pla |
| `tgb hooks install|remove` | avisos automàtics als hooks de Claude Code |

Codis de sortida: `0` fet · `1` error · `2` sense resposta (timeout) · `3` cap ordre nova.

---

## Els tres fluxos que importen

### 1. Deixar-lo treballant i que t'avisi

```bash
tgb status "desplegant la web"
# ... l'agent fa la feina ...
tgb done "desplegat i verificat"
```

Amb Claude Code, a més, es pot instal·lar una vegada i prou:

```bash
tgb hooks install
```

Això afegeix els events `Stop`, `Notification` i `PermissionRequest` a
`~/.claude/settings.json` (respectant els hooks que ja hi hagi). A partir d'aquí reps un
missatge quan Claude acaba o quan et demana permís, sense que l'agent hagi de fer res.

### 2. Tenir un dubte i preguntar

```bash
tgb ask "El desplegament toca producció. Tiro?" -o "sí|espera"
```

Al mòbil reps la pregunta amb dos botons. Amb un toc, la resposta arriba a l'agent i
segueix sol. Si no respons a temps, `tgb` surt amb codi 2 i l'agent decideix si atura
o continua amb una suposició.

### 3. Donar ordres mentrestant

Tu escrius al bot: *«fes-ho en català»*, *«no facis push encara»*, *«la foto 3 és la bona»*.
L'agent ho recull quan toqui:

```bash
tgb check || true      # mostra les ordres noves; exit 3 si no n'hi ha
```

Si vols que arribin sempre sense que l'agent pregunti, deixa el dimoni engegat:

```bash
tgb daemon start       # s'atura sol en reiniciar; torna'l a engegar o posa'l al login
```

> Només un procés pot fer `getUpdates` alhora (Telegram retorna 409 si n'hi ha dos).
> `tgb` ho resol amb un pany de fitxer: si el dimoni corre, `ask` i `check` llegeixen
> l'inbox que omple el dimoni.

---

## A la feina

Tot és al mateix lloc: `tgb` és un fitxer. Per portar-ho a una altra màquina:

```bash
scp tgb README.md SKILL.md install.sh equip:/tmp/tgb/   # o zip, o un repo privat
ssh equip 'cd /tmp/tgb && ./install.sh && tgb setup'
```

Cada màquina pot fer servir **el mateix bot** (el xat és el mateix) o un de propi. Si vols
separar feina i casa, crea dos bots i dos perfils:

```bash
TGB_CONFIG_DIR=~/.config/tgb-feina TGB_STATE_DIR=~/.local/share/tgb-feina tgb setup
```

Funciona amb qualsevol agent perquè no depèn de cap protocol: només cal que l'agent pugui
executar `tgb` i llegir stdout.

---

## Seguretat

- Només s'accepten missatges del xat configurat (`chat_id`) i de la llista `allow_ids`.
- El token viu a `~/.config/tgb/config.json` (600). Si es filtra: @BotFather → `/revoke`.
- Cap servei intermedi: les crides van directes a `api.telegram.org`.
- `tgb hooks install` fa una còpia de seguretat de `settings.json` abans de tocar-lo.

---

## Estat

`/status` · `tgb doctor` · `tgb config` (token amagat) · `tail -f ~/.local/share/tgb/daemon.log`
