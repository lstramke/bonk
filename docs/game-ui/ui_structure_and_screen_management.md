# UI-Struktur und Screen-Management

## Ziel und Geltungsbereich

Dieses Dokument legt den konzeptionellen Aufbau und die Navigation der Spieloberfläche fest. Es ergänzt die [UI-Bibliotheksentscheidung](./ui_decision_docs.md): raygui stellt die Controls bereit; ein kleiner, projektspezifischer UI-Manager organisiert Screens und Overlays.

## Screen-Modell

Es gibt jeweils genau einen aktiven Vollbild-Screen:

- **Home** – Einstieg, Spielstart, Einstellungen und Beenden
- **Settings** – Optionen, gegliedert in mehrere Reiter
- **Game Setup** – Auswahl und Konfiguration vor einer Partie
- **Gameplay** – Spielansicht und HUD

Der UI-Manager hält den aktiven Screen und ist für dessen Zeichnen und Eingabe zuständig. Screens melden Navigationswünsche an den Manager, statt andere Screens direkt aufzurufen. So bleibt der Wechsel zentral und nachvollziehbar.

Das HUD ist Bestandteil des Gameplay-Screens und kein eigener Screen. Es zeigt während des Spiels benötigte Informationen an.

## Navigation: Hybrid aus Wechseln und Overlays

Normale Navigation ersetzt den aktiven Vollbild-Screen. Temporäre Dialoge und Menüs werden als Overlays darübergelegt. Der Manager zeichnet zuerst den aktiven Screen und danach die Overlays in ihrer Stapelreihenfolge. Eingaben gehen ausschließlich an das oberste Overlay, falls eines vorhanden ist; sonst an den aktiven Screen.

Ein Overlay kann den darunterliegenden Screen vorübergehend blockieren, ohne dessen Zustand zu verwerfen. Beim Schließen wird das Overlay entfernt und der darunterliegende Screen wieder aktiv. Dadurch bleibt zum Beispiel die Partie beim Öffnen des Pause-Menüs erhalten.

### Vorgesehener Navigationsfluss

```mermaid
flowchart TD
    H[Home] -->|Spielen| GS[Game Setup]
    H -->|Einstellungen| S[Settings]
    S -->|Zurück| H
    GS -->|Zurück| H
    GS -->|Partie starten| G[Gameplay mit HUD]
    G -->|Pause öffnen| P[Pause-Overlay]
    P -->|Fortsetzen| G
    P -->|Einstellungen| SO[Settings-Overlay]
    SO -->|Zurück| P
    P -->|Zum Home Screen| H
```

Settings aus dem Home Screen ersetzt den aktiven Screen. Settings aus der Pause liegt als Overlay über dem pausierten Spiel; beide Wege verwenden denselben Settings-Inhalt, unterscheiden sich aber im Rücksprungziel.

## Layout- und Eingabeprinzipien

- raygui-Controls werden an expliziten Rechtecken gezeichnet.
- Ein kleines gemeinsames Grid-/Flex-Utility ordnet die Elemente von Home, Settings und Game Setup an; es soll kein allgemeines Layout-Framework werden.
- Das HUD verwendet feste Anker und Abstände relativ zur Spielfläche, damit Statusanzeigen an vorhersehbaren Positionen bleiben.
- Screen-Wechsel und Overlay-Aktionen werden zentral vom Manager verarbeitet.
- Screens behandeln ihre UI-Eingaben, nicht die Spielsimulation. Die Gameplay-Integration wird separat umgesetzt.

## Umsetzungsschnitt

Die spätere UI-Infrastruktur benötigt zunächst:

1. eine Kennung des aktiven Vollbild-Screens,
2. eine kleine Menge zentraler Navigationsaktionen (Screen wechseln, Overlay öffnen, Overlay schließen),
3. einen Overlay-Stack für Pause- und Bestätigungsdialoge,
4. gemeinsame Layout-Helfer für die Menüs.

Animationen, komplexe Lebenszyklen und ein allgemeines Komponenten- oder Layoutsystem sind für den aktuellen Umfang nicht vorausgesetzt.
