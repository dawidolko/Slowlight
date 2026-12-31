---
title: Jak Slowlight oszczędza energię, z pomiarami
description: "Dlaczego animowana tapeta może być tania: dokładny sen, warstwa liczona rzadko, mniejszy obraz i pełny postój za oknami oraz po blokadzie."
heading: Dlaczego jest lekki
---

Animowane tapety mają złą opinię i jest ku temu powód: wiele z nich odtwarza film 4K albo uruchamia przeglądarkę w 60 klatkach na sekundę, przez cały dzień, za oknami. Slowlight usuwa tę pracę w ustalonej kolejności. Najlepsza klatka to ta, której nie trzeba rysować.

## 1. Nie rysować, gdy nikt nie patrzy

Raz na sekundę program sprawdza każdy ekran.

- **Okna zasłaniają ekran.** Na macOS, w Windows i na X11 program sumuje dokładną powierzchnię okien nad pulpitem. Od 97% ekran całkiem staje. Wystarczy jedno okno na pełnym ekranie albo dwa obok siebie.
- **Wayland** nie mówi programom o innych oknach. Tam kompozytor prosi o następną klatkę tylko wtedy, gdy tapetę widać, a Slowlight na to czeka.
- **Komputer jest zablokowany albo ekran śpi.** Wszystko staje.

Każdy ekran decyduje za siebie, więc film na jednym nie zatrzymuje drugiego.

## 2. Rysować mało klatek i dokładnie spać

Granicą są 24 klatki na sekundę, a niektóre sceny proszą o 12 albo 15, bo nic w nich nie rusza się na tyle szybko, żeby potrzebować więcej. Między klatkami program podaje systemowi dokładną porę następnej i śpi. Żadna pętla nie pyta w kółko, czy to już.

Na baterii domyślnie rysuje się jedna klatka na minutę. Światło dalej idzie za godziną.

## 3. Kosztowną część liczyć rzadko

Wydmy, góry i las są drogie w liczeniu, ale zmieniają się tylko ze słońcem. Trafiają do osobnej warstwy raz na minutę, a i to w 32 pasach, żeby żadna klatka nie trwała długo. Zwykła klatka czyta tę warstwę i dodaje to, co się rusza.

## 4. Rysować mniejszy obraz

Miękkie rzeczy, takie jak mgła, piasek i woda, nie potrzebują każdego piksela. Scena zaczyna od 75% szerokości i wysokości, czyli 56% pikseli, i jest powiększana filtrem, który zachowuje ostre krawędzie. Drobny szum, mniejszy niż jeden stopień koloru, ukrywa pasy, które byłoby widać na łagodnym przejściu.

Silnik pyta kartę graficzną, ile trwała każda klatka. Jeśli karta pracuje dłużej niż jedną piątą czasu między klatkami, obraz zmniejsza się o jeden stopień. To część czasu, a nie liczba milisekund, bo karta, która ma mało pracy, zwalnia zegar i tę samą klatkę rysuje dłużej. Rośnie z powrotem dopiero wtedy, gdy większy rozmiar na pewno się zmieści, więc nie skacze między dwoma.

## 5. Wybrać właściwą kartę graficzną

Laptop z dwiema kartami używa tej, która bierze mniej prądu. Program trzyma kilka tekstur wielkości ekranu i żadnych filmów, przeglądarki ani plików z obrazami.

## 6. Trzymaj okno z daleka

Galeria i ikona to osobne programy. Tapeta nic o nich nie wie i kosztuje tyle samo z nimi i bez nich. Okno raz na sekundę sprawdza, czy coś się zmieniło, i tylko wtedy rysuje się od nowa. Gdy je zamkniesz, cała jego pamięć wraca do systemu.

Tabela pokazuje pamięć otwartego okna, pamięć ikony i czas procesora, który nietknięte okno zużyło w 30 sekund. Maszyny testowe CI rysują programowo albo na wirtualnej karcie graficznej.

| System | Okno | Ikona | Procesor |
| --- | --- | --- | --- |
| macOS 26, Apple silicon | 98 MB | 68 MB | 0,01 s |
| Windows Server 2025 | 71 MB | 13 MB | 0,03 s |
| Ubuntu 26.04, X11 | 164 MB | 9 MB | poniżej 1 s |

Zmierzone 31 grudnia 2026 przez `.tools/ci/window.sh` i `.tools/ci/window-windows.ps1` w [tym przebiegu](https://github.com/dawidolko/Slowlight/actions/runs/52901937928). Pamięć to wartość, którą system podaje dla procesu, razem z bibliotekami wspólnymi z innymi programami. Linux liczy tu tylko pełne sekundy.
