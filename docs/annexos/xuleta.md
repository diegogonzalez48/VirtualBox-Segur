# Annex A · Xuleta d'ordres

| Per a… | Ordre |
| --- | --- |
| Versió | `VBoxManage --version` |
| Llistar màquines / les engegades | `VBoxManage list vms` / `VBoxManage list runningvms` |
| Tipus de sistema | `VBoxManage list ostypes` |
| Crear i registrar | `VBoxManage createvm --name M --ostype Ubuntu_64 --register` |
| Configurar | `VBoxManage modifyvm M --cpus=2 --memory=4096 --nic1=nat` |
| Disc nou | `VBoxManage createmedium disk --filename M.vdi --size 25600` |
| Instal·lació desatesa | `VBoxManage unattended install M --iso=… --password-file=… --install-additions` |
| Engegar sense finestra | `VBoxManage startvm M --type headless` |
| Estat | `VBoxManage showvminfo M --machinereadable \| grep ^VMState=` |
| Aturada ordenada / forçada | `VBoxManage controlvm M acpipowerbutton` / `… poweroff` |
| Resolució del convidat | `VBoxManage controlvm M setvideomodehint 1280 800 32` |
| Ordre dins la màquina | `VBoxManage guestcontrol M run --username=U --passwordfile=F --exe=/bin/sh -- -c 'ordre'` |
| Copiar a la màquina | `VBoxManage guestcontrol M copyto --username=U --passwordfile=F --target-directory=/tmp/ fitxer` |
| Propietats del convidat | `VBoxManage guestproperty enumerate M` |
| Gravar la pantalla | `VBoxManage modifyvm M --recording=on --recording-file=…` |
| Extension Pack | `VBoxManage list extpacks` |
| Esborrar màquina i disc | `VBoxManage unregistervm M --delete` |
