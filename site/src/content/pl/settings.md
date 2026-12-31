---
title: Ustawienia, polecenia i plik konfiguracji Slowlight
description: "Wszystkie polecenia i wszystkie linie config.toml: liczba klatek, rozmiar rysowania, bateria, wschód i zachód, lista tapet i osobna tapeta na ekran."
heading: Ustawienia i polecenia
---

Okno ma ustawienia, których potrzebuje większość osób. Wszystkie są w jednym pliku tekstowym, a działająca tapeta czyta go ponownie w ciągu sekundy od zmiany.

## Polecenia

| Polecenie | Co robi |
| --- | --- |
| `slowlight list` | Pokazuje wszystkie tapety i ich palety |
| `slowlight set dunes --palette namib` | Wybiera tapetę |
| `slowlight start`, `slowlight stop` | Uruchamia w tle, kończy |
| `slowlight pause`, `slowlight resume` | Zatrzymuje ruch, wznawia go |
| `slowlight run` | Działa w tym terminalu; `--window` pokazuje tapetę w oknie, `--still` rysuje jedną klatkę na minutę |
| `slowlight still rain --size 3840x2160 --hour 22` | Zapisuje jeden obraz, PNG albo JPG |
| `slowlight export gnome dunes` | Zapisuje 24 obrazy i plik XML dla GNOME |
| `slowlight export web dunes` | Zapisuje folder ze stroną dla Lively, Plash albo przeglądarki |
| `slowlight autostart on` | Uruchamia razem z sesją; także `off` i `status` |
| `slowlight screens` | Nazwy podłączonych ekranów, do pliku ustawień |
| `slowlight measure` | Ile kosztuje klatka każdej tapety na Twoim komputerze |
| `slowlight check moja.wgsl` | Sprawdza Twoją własną tapetę |
| `slowlight config` | Ścieżka pliku ustawień |
| `slowlight-window` | Otwiera okno i dodaje ikonę obok zegara |
| `slowlight-window tray` | Sama ikona |

## Plik

`slowlight config` tworzy go i wypisuje jego ścieżkę.

| Linia | Znaczenie |
| --- | --- |
| `wallpaper = "dunes"` | Nazwa z `slowlight list` albo ścieżka do własnego pliku `.wgsl` |
| `palette = ""` | Puste oznacza pierwszą paletę |
| `fps = 24` | Górna granica. Tapeta może prosić o mniej |
| `scale = 0.0` | Rozmiar rysowanego obrazu względem ekranu. `0.0` zostawia wybór silnikowi |
| `gpu_share = 0.2` | Jaką część czasu między klatkami może pracować karta graficzna, gdy wybiera silnik |
| `pause_when_covered = true` | Brak klatek, gdy okna zasłaniają ekran |
| `on_battery = "still"` | `still`: jedna klatka na minutę. `slow`: połowa prędkości. `run`: bez zmian |
| `still = false` | `true` zawsze rysuje jedną klatkę na minutę |
| `sunrise = "06:30"`, `sunset = "20:00"` | Twój dzień. Program nie wie, gdzie jesteś, i nie pyta |
| `hour = ""` | Puste oznacza Twój zegar. `"18:30"` zatrzymuje światło na tej godzinie |
| `playlist = []` | Na przykład `["ink", "rain", "pines"]` |
| `change_hours = 24` | Jak długo zostaje każda tapeta z listy |
| `language = "en"` | Język okna: `en` albo `pl` |

## Inna tapeta na każdym ekranie

```
[[screen]]
name = "DP-1"
wallpaper = "polaris"
palette = "cyanotype"

[[screen]]
name = "HDMI-A-1"
wallpaper = "rain"
```

Nazwy wypisuje `slowlight screens`.
