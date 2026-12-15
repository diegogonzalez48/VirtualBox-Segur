# 4 · guestcontrol: ordres dins la màquina

Amb les Guest Additions instal·lades, l'amfitrió pot executar programes i copiar fitxers dins la màquina
**sense xarxa ni SSH**. Cal l'usuari i la contrasenya del convidat.

## Executar

```bash
VBoxManage guestcontrol prova run --username=demo --passwordfile="$HOME/clau-prova" \
  --exe=/bin/sh --wait-stdout --wait-stderr -- -c 'uname -a; id'
```

!!! warning "A la 7.2 no es repeteix el nom del programa"
    Després de `--` van **només els arguments**. Si escrius `-- sh -c 'ordre'`, el shell rep `sh` com a
    nom de fitxer i falla amb `/bin/sh: 0: cannot open sh: No such file`. Correcte: `--exe=/bin/sh -- -c 'ordre'`.
    El manual ho confirma: el nom del programa (argv[0]) té la seva pròpia opció, `--arg0=nom`
    (*User Guide 7.2*, apartat 15.24.2.4).

## Copiar fitxers

```bash
VBoxManage guestcontrol prova copyto --username=demo --passwordfile="$HOME/clau-prova" \
  --target-directory=/tmp/ fitxer1 fitxer2
```

## Com a root, sense posar la contrasenya a la línia d'ordres

La contrasenya no ha d'aparèixer mai com a argument (es veuria amb `ps`). Es copia en un fitxer 600 dins
la màquina i `sudo` la llegeix per l'entrada estàndard:

```bash
VBoxManage guestcontrol prova run --username=demo --passwordfile="$HOME/clau-prova" \
  --exe=/bin/sh --wait-stdout -- -c "sudo -S -p '' apt-get update < /tmp/clau"
```

## Esperar que estigui llest

Just després de la instal·lació, `guestcontrol` falla una estona (l'usuari encara no existeix o la sessió
no es pot crear). Un bucle que **mostri l'últim error** estalvia molt de temps:

```bash
until err=$(VBoxManage guestcontrol prova run --username=demo --passwordfile="$HOME/clau-prova" \
              --exe=/bin/true 2>&1 >/dev/null); do
  echo "esperant… ${err##*error: }"; sleep 10
done
```

## Propietats del convidat

```bash
VBoxManage guestproperty enumerate prova                     # des de l'amfitrió
sudo VBoxControl --nologo guestproperty get /VirtualBox/HostInfo/VBoxVer   # des de dins (cal root)
```
