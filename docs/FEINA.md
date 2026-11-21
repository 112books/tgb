# Portar-ho a una altra màquina (feina)

## Instal·lació

```bash
git clone https://github.com/112books/tgb.git ~/tools/tgb
cd ~/tools/tgb
./install.sh
tgb setup          # token de @BotFather (pot ser el mateix bot o un de propi)
tgb doctor
```

Requisits: `python3` 3.8+ i macOS o Linux. A Windows caldria adaptar el pany de fitxer
(`fcntl`), que és l'única part no portable.

## Un bot o dos?

- **Un sol bot per a totes les màquines**: tots els avisos arriben al mateix xat i les respostes
  es veuen des de qualsevol màquina. Més còmode, menys aïllament: si una màquina està
  compromesa, el token afecta totes.
- **Un bot per màquina**: aïllament total; has de saber a quin bot escrius.

Per separar perfils en una mateixa màquina:

```bash
TGB_CONFIG_DIR=~/.config/tgb-feina TGB_STATE_DIR=~/.local/share/tgb-feina tgb setup
```

## Dimoni a Linux

```bash
tgb daemon install          # escriu ~/.config/systemd/user/tgb.service i l'activa
loginctl enable-linger $USER  # opcional: que corri sense sessió oberta
```

## Ordres útils

```bash
tgb daemon status
journalctl --user -u tgb -f          # Linux
tail -f ~/.local/share/tgb/daemon.log # macOS
```
