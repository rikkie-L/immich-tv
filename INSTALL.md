# Immich TV — installatie

Een app voor Android TV / NVIDIA Shield om je eigen Immich-foto's op de tv te bekijken:
tijdlijn per dag, albums, herinneringen en diavoorstellingen.

## Wat je nodig hebt

- Een eigen **Immich-server**, bereikbaar via **https://** (bijvoorbeeld achter een reverse proxy
  met een geldig certificaat). Gewone `http://` wordt door de app geweigerd.
- Een **API-key** van je Immich-account met deze rechten:

  | Recht | Waarvoor |
  |---|---|
  | `asset.read` | tijdlijn en fotogegevens |
  | `asset.view` | thumbnails |
  | `asset.download` | foto's in volle kwaliteit en video's |
  | `album.read` | albums |
  | `memory.read` | herinneringen |
  | `server.about` | verbindingstest |

  Maak hem aan in Immich: **Account Settings → API Keys → New API Key**. Alleen lezen is genoeg.

## Installeren op de tv

1. Zet het APK-bestand (`immich-tv-<versie>.apk`) op de tv, bijvoorbeeld:
   - met een USB-stick, of
   - draadloos met de app *Send Files to TV*, of
   - met adb: `adb install immich-tv-<versie>.apk`
2. Open het bestand op de tv met een bestandsbeheerder (bijvoorbeeld *File Commander*) en kies
   **Installeren**.
3. Vraagt de tv om toestemming voor **onbekende bronnen**, sta het dan toe voor die bestandsbeheerder.

## Instellen

Open de app. Op het eerste scherm kun je:

- **met je telefoon** de QR-code scannen, daar het server-adres en de API-key plakken en op
  *Send to TV* tikken (telefoon en tv moeten in hetzelfde netwerk zitten), of
- met de afstandsbediening het server-adres (`https://...`) en de API-key invullen en op
  **Connect** drukken.

## Werkt het niet?

- **"Unable to resolve host"**: de tv vindt de naam van je server niet. Gebruikt je server een naam
  die alleen in je eigen netwerk bestaat (bijvoorbeeld via Pi-hole of je router), zorg dan dat de
  tv die DNS-server gebruikt, en zet *Privé-DNS* op de tv uit.
- **"No access … (403)"**: de API-key mist een van de rechten hierboven.
- **Lege tijdlijn**: controleer of je in de Immich-webinterface wel foto's ziet met hetzelfde account.

## Bijwerken

Installeer een nieuwe APK gewoon over de oude heen; je instellingen blijven bewaard.
