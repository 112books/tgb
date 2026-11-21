# Seguretat

Auditoria feta el 20/11/2026 sobre el codi de `tgb` 2.0 i la instal·lació real a macOS.

## Model de risc

**Actius**

| Actiu | On viu | Impacte si es filtra |
|---|---|---|
| Token del bot | `~/.config/tgb/config.json` | Control total del bot: llegir tots els updates i enviar com el bot |
| Missatges i ordres | `~/.local/share/tgb/inbox.jsonl` | Contingut de la conversa de treball |
| Cursors i estat | `~/.local/share/tgb/` | Baix (metadades) |
| Codi font | `112books/tgb` (públic) | Cap: no conté secrets |

**Adversaris considerats**

1. Un altre usuari de la mateixa màquina.
2. Qui intercepta la xarxa.
3. Qui aconsegueix el token del bot.
4. Qui aconsegueix el compte de Telegram de l'usuari (el canal d'ordres és un canal d'execució).
5. Text maliciós dins un missatge que arribi a l'agent (prompt injection).

## Controls implementats

| Control | Com |
|---|---|
| El token no surt mai per pantalla | `tgb config` mostra `<ocult>` i només el `bot_id`; `tgb setup` llegeix amb `getpass` |
| El token no va per argument | `tgb setup --token` avisa que queda a l'historial i a `ps` |
| El token no apareix als errors | els missatges d'error porten mètode i codi HTTP, mai la URL |
| Permisos | `config.json` 600; el directori d'estat 700 i `inbox.jsonl` 600 |
| Només el xat autoritzat | cada update es filtra per `chat_id` (`allow_ids`); la resta s'ignora |
| Xifrat en trànsit | HTTPS a `api.telegram.org` amb la verificació de certificat per defecte de Python |
| Cap tercer | sense proxy, sense servei intermedi, sense analytics |
| Sense dependències | només biblioteca estàndard: no hi ha cadena de subministrament de paquets |
| Estat local fora del repo | `.tgb/` va al `.gitignore` de cada projecte |
| No s'executa res del missatge | el text es desa i s'imprimeix; mai s'interpola en una ordre de shell |
| HTML escapat | `esc()` abans d'enviar, per no permetre injecció de marcatge |

## Troballes d'aquesta auditoria

| # | Troballa | Gravitat | Estat |
|---|---|---|---|
| 1 | `tgb config` ensenyava 10 caràcters del token | Mitjana | **Corregit**: `<ocult>` |
| 2 | `tgb setup` mostrava el token mentre s'enganxava | Baixa | **Corregit**: `getpass` |
| 3 | `inbox.jsonl` i el directori d'estat eren 644/755 | Baixa | **Corregit**: 600/700 |
| 4 | Dos processos podien fer `getUpdates` alhora (409) i un d'ells podia rebre l'ordre de l'altre | **Alta** (disponibilitat) | **Corregit**: un sol poller (pany + detecció de dimoni + tolerància al 409) |
| 5 | Els hooks resolien el projecte pel `cwd` del procés, no pel de l'event | Baixa | **Corregit**: `project_slug_at()` |
| 6 | Repo públic `112books/tgb` | — | **Auditat**: 4 fitxers, cap token a l'historial |
| 7 | Staging `.tgb2/` dins del repo públic de pocallum | Baixa | **Pendent de netejar** (exclòs de git, però no hauria de viure dins un repo) |

## Riscos residuals (no es poden eliminar)

1. **El token és poder absolut sobre el bot.** Qui el tingui pot llegir i escriure com el bot.
   No hi ha permisos granulars a la Bot API. Mitigació: 600, no compartir-lo, revocar si cal.
2. **El compte de Telegram és un canal d'execució.** Si algú entra al teu Telegram pot manar
   ordres a l'agent. Cal 2FA al compte i contrasenya al mòbil. L'agent ha de demanar
   confirmació abans d'accions destructives, encara que l'ordre arribi per Telegram.
3. **Els missatges es guarden en clar** a `inbox.jsonl`. Qui tingui accés al teu usuari els llegeix.
   No hi posis mai contrasenyes pel xat.
4. **`tgb send --file` pot enviar qualsevol fitxer llegible.** És una funció, i també una via
   d'exfiltració si un agent es comporta malament. No donar permisos amplis sense necessitat.
5. **El dimoni corre amb els teus privilegis.** Si substitueixes el binari per una versió
   maliciosa, s'executa a l'arrencada. Instal·la sempre des del repo i revisa el diff.
6. **Sense pinning de certificat.** Es confia en l'AC comercial. Acceptable per a l'ús previst.

## Si es filtra el token

1. Telegram → @BotFather → `/revoke` → token nou.
2. `tgb setup` amb el token nou.
3. Revisa els missatges recents del bot: algú podia estar llegint-los.

## Checklist per a una màquina nova

```bash
ls -l ~/.config/tgb/config.json        # ha de ser -rw------- (600)
ls -ld ~/.local/share/tgb              # ha de ser drwx------ (700)
tgb config                             # el token ha de sortir <ocult>
grep -r "bot[0-9]\{6,\}:" ~/projectes # cap token dins de repos
```
