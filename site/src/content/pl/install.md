---
title: Instalacja Slowlight na Windows, macOS i Linux
description: Pobierz jeden mały plik, wybierz tapetę i uruchom. Co zrobić z ostrzeżeniem o niepodpisanym programie i jak włączać tapetę razem z sesją.
heading: Instalacja
---

Nie ma instalatora. Rozpakuj Slowlight, gdzie chcesz, i otwórz jego okno: wybierz tapetę, naciśnij Ustaw tę tapetę i zamknij okno. Ustawienia są w jednym pliku. Żeby usunąć Slowlight, skasuj ten plik i program.

Programy **nie są podpisane**, bo certyfikat kosztuje co roku. System może Cię ostrzec. Niżej jest napisane, co zobaczysz. Pobrany plik możesz porównać z `SHA256SUMS.txt` na [stronie wydania](https://github.com/dawidolko/Slowlight/releases/latest) albo zbudować program samodzielnie.

## macOS

Jedno archiwum dla procesorów Apple i Intel. W Terminalu:

```
curl -L https://github.com/dawidolko/Slowlight/releases/latest/download/slowlight-macos-universal.tar.gz | tar xz
open Slowlight.app
```

Plik pobrany przez `curl` otwiera się bez ostrzeżenia. Jeśli pobierzesz go przeglądarką, macOS powie, że nie może sprawdzić programu. Wtedy usuń znacznik, który dodała przeglądarka:

```
xattr -dr com.apple.quarantine Slowlight.app
```

albo otwórz Ustawienia systemowe, Prywatność i ochrona, przewiń w dół i wybierz Otwórz mimo to.

Tapeta to okno na poziomie pulpitu, pod ikonami i na każdym biurku. Twój własny obraz pulpitu zostaje bez zmian i wraca po `./slowlight stop`.

## Windows

Dla Windows 10 i 11, 64-bitowych. W PowerShellu:

```
curl.exe -LO https://github.com/dawidolko/Slowlight/releases/latest/download/slowlight-windows-x64.zip
tar -xf slowlight-windows-x64.zip
.\slowlight-window.exe
```

Jeśli pobierzesz go przeglądarką i otworzysz `slowlight-window.exe` z Eksploratora, SmartScreen może pokazać „System Windows ochronił ten komputer”. Wybierz Więcej informacji, a potem Uruchom mimo to.

Tapeta trafia za ikony pulpitu, tam, gdzie Eksplorator trzyma swój obraz. Jeśli Eksplorator uruchomi się ponownie, włącz Slowlight jeszcze raz.

## Linux

Potrzebny jest działający sterownik Vulkan albo OpenGL. Dystrybucje z pulpitem instalują go domyślnie.

```
curl -L https://github.com/dawidolko/Slowlight/releases/latest/download/slowlight-linux-x64.tar.gz | tar xz
./slowlight-window
```

To, gdzie trafi tapeta, zależy od Twojego pulpitu:

- **Sway, Hyprland, KDE Plasma i inne pulpity Wayland z protokołem layer shell:** tapeta trafia na warstwę tła. W Plasmie ta warstwa leży nad ikonami, bo Plasma rysuje ikony razem z własną tapetą.
- **X11 ze zwykłym menedżerem okien**, na przykład Openbox albo i3: tapeta jest oknem typu „pulpit”, pod wszystkimi innymi.
- **X11 z pulpitem, który sam rysuje ikony** (Xfce, Cinnamon, MATE): taki pulpit jest nieprzezroczystym oknem. Tapeta może zasłonić ikony albo leżeć za nimi.
- **GNOME na Waylandzie:** tam żaden program nie może rysować za ikonami. Użyj zestawu godzinowego opisanego niżej. Zmienia się z godziną, ale się nie rusza.

### Zestaw godzinowy dla GNOME

```
./slowlight export gnome dunes --size 2560x1440
```

Polecenie zapisuje 24 obrazy i plik XML w `~/.local/share/backgrounds/slowlight` i wypisuje komendę, która je włącza. GNOME przez cały dzień płynnie zmienia jeden obraz w następny, a żaden program nie działa.

## Okno i ikona

Okno pokazuje wszystkie tapety z ich kolorami. Ikona zostaje na pasku menu w macOS, obok zegara w Windows i na panelu w Linuksie: możesz z niej wstrzymać tapetę, przejść do następnej i znów otworzyć okno. GNOME pokazuje takie ikony tylko z [rozszerzeniem AppIndicator](https://extensions.gnome.org/extension/615/appindicator-support/), które Ubuntu ma od razu.

Okno, ikona i tapeta to trzy osobne procesy. Zamknięcie okna oddaje jego pamięć i niczego nie zmienia na pulpicie. Jeśli nie chcesz ani okna, ani ikony, użyj terminala: `slowlight set dunes`, a potem `slowlight start`.

Własne pliki `.wgsl` pojawią się w galerii, gdy włożysz je do folderu `wallpapers` obok pliku ustawień.

## Uruchamianie razem z sesją

Zaznacz Uruchamiaj razem z systemem w ustawieniach okna albo wpisz:

```
./slowlight autostart on
```

`off` to cofa. Na macOS powstaje LaunchAgent, w Windows wartość Run w Twojej części rejestru, w Linuksie plik w `~/.config/autostart`.

## W Lively albo Plash

Jeśli używasz już [Lively](https://github.com/lively-community/lively) albo [Plash](https://github.com/sindresorhus/Plash), zapisz tapetę jako folder ze stroną:

```
./slowlight export web rain
```

Przeciągnij folder na okno Lively. W Plash wybierz Open Local Website. Strona kosztuje więcej niż program, bo uruchamia silnik przeglądarki.

## Zbuduj samodzielnie

Z [Rustem](https://rustup.rs) 1.95 lub nowszym:

```
cargo install --git https://github.com/dawidolko/Slowlight slowlight slowlight-window
```

## Co naprawdę sprawdzono

Każda zmiana uruchamia program na prawdziwych maszynach GitHub Actions z Windows Server 2025, macOS i Ubuntu, robi zdjęcie pulpitu i sprawdza, czy program staje pod oknem. Na Ubuntu odbywa się to w Openboksie na X11 i w Sway na Waylandzie. Tak samo otwierane jest okno z ikoną, na Ubuntu w X11.

Nikt jeszcze nie sprawdził go na Hyprlandzie, w KDE Plasma, w Windows 10 ani na Macu z procesorem Intel. Jeśli to zrobisz, [napisz, jak poszło](https://github.com/dawidolko/Slowlight/issues).
