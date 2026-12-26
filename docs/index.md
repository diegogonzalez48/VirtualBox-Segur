# VirtualBox segur

Guia pràctica per fer servir **VirtualBox 7.2** des de la **línia d'ordres** i pensant en la
**ciberseguretat**, amb **Ubuntu 26.04 LTS** com a amfitrió i com a convidat. CFGS ASIX, perfil
professional en ciberseguretat. Curs 2026-27.

!!! info "Què aprendràs, en una frase"
    A crear màquines virtuals només amb `VBoxManage`, instal·lar-hi Ubuntu sense tocar el teclat,
    executar-hi ordres des de fora amb `guestcontrol` i gravar-ho tot en un vídeo amb subtítols.
    Tot amb un sol guió que es pot llegir, revisar i tornar a executar.

```text
 VBoxManage createvm ─► unattended install ─► Guest Additions ─► guestcontrol ─► gravació ─► vídeo
 (màquina buida)        (Ubuntu desatès)      (integració)        (ordres dins)    (webm)      (mp4 + subtítols)
```

## Per què des de la seguretat

- **Reproduïble**: la màquina es crea amb un guió; si es trenca, s'esborra i es torna a fer igual.
- **Superfície mínima**: porta-retalls i arrossegar desactivats, xarxa NAT, sense carpetes compartides.
- **Secrets fora del codi**: la contrasenya de la màquina és aleatòria i viu en un fitxer amb permisos 600.
- **Cadena de subministrament**: VirtualBox des del repositori signat d'Oracle i ISO d'Ubuntu verificada
  amb SHA-256. L'*Extension Pack* és opcional i té una llicència a part.

## Ruta d'aprenentatge

| Pas | Pàgina | Què aprens | Temps |
| --- | --- | --- | --- |
| 1 | [Instal·lació segura](installacio.md) | VirtualBox 7.2 del repositori d'Oracle, clau verificada, Extension Pack | 20 min |
| 2 | [VBoxManage](vboxmanage.md) | Crear, configurar, engegar i esborrar màquines des de la terminal | 30 min |
| 3 | [Instal·lació desatesa](desatesa.md) | `unattended install` d'Ubuntu 26.04 Server i Desktop | 45 min |
| 4 | [guestcontrol](guestcontrol.md) | Executar ordres i copiar fitxers dins la màquina | 30 min |
| 5 | [Gravació](gravacio.md) | Gravar la pantalla de la màquina i muntar un vídeo amb subtítols | 30 min |
| 6 | [Seguretat](seguretat.md) | Model d'amenaces i llista de comprovació | 20 min |
| 7 | [Manteniment](manteniment.md) | VirtualBox, Extension Pack i Guest Additions sempre al dia | 15 min |
| Lab | [Demo gravada](laboratoris/demo-gravada.md) | Tot junt: vídeo d'una instal·lació completa, server i desktop | 1-2 h |

## Requisits

- Ubuntu 26.04 LTS (o una distribució amb VirtualBox 7.2) en un PC x86-64 amb virtualització activada.
- 8 GB de RAM com a mínim (16 GB o més per a l'edició desktop) i 55 GB lliures.
- Connexió a Internet per baixar la ISO i els paquets.

!!! note "Llicència i autoria"
    Material docent de Diego González (curs 2026-27), amb llicència [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca). Les marques citades són dels seus propietaris.
    VirtualBox és de Oracle; Ubuntu és una marca de Canonical.
