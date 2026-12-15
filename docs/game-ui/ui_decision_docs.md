
# UI-Bibliotheksentscheidung

## Umfang

Diese Entscheidung vergleicht raygui und orui anhand der geplanten Screens:

- Home Screen mit Menüaktionen
- Settings Screen mit mehreren Reitern und verstellbaren Optionen
- In-Game Screen mit HUD

Eine Inventarverwaltung oder vergleichbare Oberfläche mit dynamischen Elementlisten ist nicht vorgesehen.

## Vergleich

| Gesichtspunkt | raygui | orui |
|---|---|---|
| Odin-/raylib-Integration | Odin enthält ein Binding unter `vendor:raylib/raygui.odin`; es kann zusammen mit dem bestehenden raylib-Paket verwendet werden. | Für Odin und raylib entwickelt, aber als separate Bibliothek einzubinden. |
| Layout | Sofortmodus mit expliziten Rechtecken. Einfach, aber Anordnung und Größenanpassung müssen vom UI-System übernommen werden. | Flex- und Grid-Layouts sowie relative und absolute Positionierung. Bietet mehr Layout-Verhalten direkt in der Bibliothek. |
| Fertige Widgets | Buttons, Checkboxen, Slider, Dropdowns, Tabs, Textfelder, Listen und weitere Controls. TabBar und Slider passen direkt zum Settings Screen; Labels und ProgressBars eignen sich für HUD-Anzeigen. | Layout-, Text-, Bild-, Scroll- und Texteingabe-Bausteine. Kein fertiger Slider; Buttons und weitere Widgets müssen aus Bausteinen zusammengesetzt werden. |
| Styling | Zentrales Styling für Farben, Schrift und Control-Maße; schnell einzurichten, aber an raygui-Controls gebunden. | Styling über Element-Konfigurationen; geeignet für individuelle Oberflächen, erfordert aber eigene Widget-Stile und Komponenten. |
| Passung zu den Screens | Deckt die benötigten Menü- und Einstellungscontrols sowie einfache HUD-Elemente ab. Die HUD-Positionen lassen sich gezielt festlegen. | Bietet mehr Layout-Flexibilität, die vor allem bei stark dynamischen oder verschachtelten Inhalten nützlich wäre. |
| Plattform und Build | Das Binding ist vorhanden; die native Bibliothek ist plattformabhängig. Odin liefert Bibliotheken für macOS und Windows, für Linux ist laut Binding eine Systembibliothek nötig. | Raylib-basierte Odin-Bibliothek. Die genaue Einbindung und Kompatibilität mit der Projekt-CI muss beim Hinzufügen geprüft werden. |
| Abhängigkeit und Lizenz | Teil des Odin-raylib-Vendor-Pakets; raygui steht unter der permissiven zlib/libpng-Lizenz. | Separate Abhängigkeit; MIT-Lizenz. Die aktuelle Version verlangt Odin ab dem Release-Zyklus März 2026. |
| Aufwand für B.O.N.K. | Die fertigen Controls sparen eigene Widget-Arbeit. Ein kleines Grid-/Flex-Utility für Home und Settings sowie feste Anker für das HUD sollten genügen. | Weniger eigene Layoutlogik, dafür mehr eigene Widgets sowie Integration und Versionspflege der separaten Bibliothek. |

## Entscheidung

**Entscheidung: raygui verwenden.** Für den Home Screen und den Settings Screen mit mehreren Reitern bietet raygui passende fertige Controls wie Buttons, TabBar und Slider. Einfache HUD-Anzeigen lassen sich mit Labels, ProgressBars und gezielt platzierten Elementen umsetzen. Da keine Inventarverwaltung oder andere komplexe dynamische Oberfläche geplant ist, rechtfertigt oruis umfassenderes Layoutsystem derzeit keine zusätzliche Abhängigkeit. Ein kleines wiederverwendbares Grid-/Flex-Utility für die Menüs und feste Anker für das HUD decken den erwarteten Layoutbedarf ab.
