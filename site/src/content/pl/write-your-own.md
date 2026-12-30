---
title: Napisz własną animowaną tapetę w jednym pliku
description: "Tapeta Slowlight to jeden plik WGSL: nagłówek z paletami i jedna funkcja, która zwraca kolor. Wypróbuj ją w edytorze na żywo na tej stronie."
heading: Napisz własną tapetę
---

Tapeta to jeden plik tekstowy. Na górze jest komentarz z nazwą i paletami, a pod nim funkcja, która dostaje punkt ekranu i zwraca kolor. Edytor powyżej uruchamia ten sam kod, który działa na pulpicie.

## Nagłówek

```
/*
Jedno lub dwa zdania o pomyśle.
---
title = "Lanterns"
summary = "Co widać, w jednym zdaniu."
fps = 24

[[palette]]
id = "evening"
title = "Evening"
day =   ["#cfe3ea", "#f4efe2", "#d98a4b", "#7a4a35", "#fff3d6", "#2f4a52"]
dusk =  ["#54557a", "#e8a878", "#c96a3e", "#553040", "#ffd9a0", "#2a2c44"]
night = ["#0b1020", "#1c2440", "#8a5a3c", "#1a1420", "#ffcf8a", "#080a14"]
*/
```

Po sześć kolorów na dzień, zmierzch i noc. Silnik miesza je według wysokości słońca, więc Twój kod prosi o `tone(2)` i dostaje odcień właściwy dla godziny.

## Funkcja

```
fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let sky = mix(tone(1), tone(0), uv.y);
  let hill = soft(vec2f(p.x * 0.7 + seconds() * 0.004, 3.0)) * 0.3 - 0.3;
  return mix(tone(3), sky, smoothstep(0.0, 2.0 * pixel(), p.y - hill));
}
```

`p` to punkt, w którym środek ekranu jest zerem, a wysokość biegnie od -1 do 1. `uv` biegnie od 0 do 1. Kolor to światło w skali liniowej; silnik przelicza je na ekran, powiększa obraz i usuwa pasy.

## Co można wywołać

| Nazwa | Co zwraca |
| --- | --- |
| `seconds()` | Czas dla ruchu. Po czterech godzinach zaczyna się od nowa, z przenikaniem |
| `hour()` | Godzina, od 0 do 24 |
| `day()`, `dusk()`, `night()` | Trzy udziały, które razem dają 1 |
| `sun_x()`, `sun_y()` | Położenie słońca, od -1 do 1 |
| `tone(i)` | Kolor palety od 0 do 5 o tej godzinie |
| `noise(p)`, `soft(p)` | Gładki szum wokół zera |
| `fbm(p, n)` | Kilka warstw szumu dodanych do siebie |
| `stars(p)` | Pole gwiazd |
| `pixel()` | Rozmiar jednego piksela w jednostkach `p`, do ostrych krawędzi |
| `aspect()` | Szerokość ekranu podzielona przez wysokość |

## Zasady, dzięki którym jest spokojnie i tanio

1. **Powoli.** Jeśli widzisz ruch podczas czytania, jest za szybki.
2. **Cicho tam, gdzie ikony.** Trzymaj mocny kontrast z dala od lewej i prawej krawędzi.
3. **Mało kroków.** Każda pętla działa dla każdego piksela. Cenę podaje `slowlight measure moja.wgsl`.
4. **Drogie i nieruchome?** Napisz drugą funkcję, `fn bake(p: vec2f, uv: vec2f) -> vec4f`, ustaw `bake = true` i czytaj wynik przez `baked(uv)`. Działa raz na minutę.
5. **Własna praca.** Nie wklejaj shaderów z Shadertoy ani z innych projektów; większości nie wolno używać ponownie.

## Uruchom

Zapisz plik jako `lanterns.wgsl`, a potem:

```
slowlight check lanterns.wgsl
slowlight run --window --wallpaper lanterns.wgsl
slowlight set lanterns.wgsl
```

Gdy tapeta działa, zmienia się po każdym zapisaniu pliku. Żeby się nią podzielić, dodaj plik do folderu `wallpapers` w [repozytorium](https://github.com/dawidolko/Slowlight) i otwórz pull request. Niczego więcej nie trzeba rejestrować.
