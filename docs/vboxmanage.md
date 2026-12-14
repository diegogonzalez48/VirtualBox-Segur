# 2 · VBoxManage: màquines des de la terminal

Tot el que fa la finestra de VirtualBox es pot fer amb `VBoxManage`. Avantatge: queda escrit, es pot
revisar i es pot repetir.

## Crear una màquina pas a pas

```bash
VM=prova
VBoxManage list ostypes | grep -A1 'ID: *Ubuntu'          # tipus de sistema disponibles
VBoxManage createvm --name "$VM" --ostype Ubuntu_64 --register

# Maquinari i reduccions de superfície
VBoxManage modifyvm "$VM" --cpus=2 --memory=4096 --vram=64 --graphicscontroller=vmsvga \
  --nic1=nat --clipboard-mode=disabled --drag-and-drop=disabled

# Disc i controladores
VBoxManage createmedium disk --filename "$HOME/VirtualBox VMs/$VM/$VM.vdi" --size 25600 --format VDI
VBoxManage storagectl "$VM" --name SATA --add sata --controller IntelAhci --portcount 2
VBoxManage storageattach "$VM" --storagectl SATA --port 0 --device 0 --type hdd \
  --medium "$HOME/VirtualBox VMs/$VM/$VM.vdi"
VBoxManage storagectl "$VM" --name IDE --add ide          # per a la ISO
```

## Engegar, mirar l'estat i aturar

```bash
VBoxManage startvm "$VM" --type headless                  # o --type gui
VBoxManage showvminfo "$VM" --machinereadable | grep ^VMState=
VBoxManage controlvm "$VM" acpipowerbutton                # aturada ordenada
VBoxManage controlvm "$VM" poweroff                       # «estirar el cable»
VBoxManage unregistervm "$VM" --delete                    # esborra la màquina i el disc
```

## Per què aquests ajustos

| Opció | Per què |
| --- | --- |
| `--nic1=nat` | La màquina surt a Internet però ningú de la xarxa hi pot entrar |
| `--clipboard-mode=disabled` | El que copies a l'amfitrió (contrasenyes!) no arriba a la màquina, ni al revés |
| `--drag-and-drop=disabled` | Cap fitxer no passa d'un costat a l'altre sense voler |
| `--graphicscontroller=vmsvga` | El recomanat per a Linux; funciona amb les Guest Additions |

!!! tip "Sortida per a guions"
    Moltes ordres tenen `--machinereadable`: la sortida és `CLAU="valor"`, fàcil de llegir amb `grep` i `cut`.
