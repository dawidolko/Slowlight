---
title: Dostępność strony i programu Slowlight
description: Jak używać Slowlight bez myszy, bez ruchu i z większym tekstem, co jest sprawdzane przed publikacją i co jeszcze nie działa dobrze.
heading: Dostępność
---

Strona powstaje zgodnie z WCAG 2.2 na poziomie AA. Automat (axe-core) czyta każdą podstronę w jasnym i ciemnym motywie przed każdą publikacją i zatrzymuje ją, gdy coś znajdzie. Automat widzi tylko część problemów, więc o pozostałych nam powiedz.

## Bez ruchu

- Każda tapeta na tej stronie ma przycisk pauzy.
- Jeśli system prosi o ograniczenie ruchu, widzisz nieruchome obrazy i nic nie rusza samo.
- „Zatrzymaj animacje” w panelu dostępności robi to samo, ale tylko na tej stronie.
- Na pulpicie `still = true` w pliku ustawień (albo `slowlight run --still` na jeden raz) zostawia tylko powolną zmianę światła.

Żadna tapeta nie miga. Promień w Beacon i światła w Rain celowo poruszają się wolno.

## Bez myszy

- Wszystko działa z klawiatury, a fokus jest zawsze widoczny.
- Na stronie tapety strzałki w lewo i w prawo przechodzą do sąsiednich.
- „Przejdź do treści” to pierwszy link każdej podstrony.

## Większy tekst i inne kolory

Przycisk z księżycem albo słońcem w nagłówku przełącza jasny i ciemny motyw. Dopóki go nie użyjesz, strona idzie za ustawieniem systemu.

Okrągły przycisk w lewym dolnym rogu otwiera panel dostępności. Zmienia rozmiar tekstu, kontrast i czcionkę oraz podkreśla linki. Wybór zostaje na tym urządzeniu. Panel to wygoda, strony mają działać bez niego.

Podstrony mieszczą się na ekranie o szerokości 320 pikseli bez przewijania na boki.

## Znane słabe punkty

- Tapeta jest obrazem. Jej opis mówi, co przedstawia, a nie co porusza się w tej chwili.
- Edytor własnej tapety zgłasza błędy tekstem, ale wynik można tylko zobaczyć.
- Program nie ma jeszcze okna z ustawieniami, tylko polecenia i plik tekstowy.

## Napisz do nas

Jeśli coś u Ciebie nie działa, [zgłoś to](https://github.com/dawidolko/Slowlight/issues/new) i podaj podstronę oraz przeglądarkę lub technologię asystującą.
