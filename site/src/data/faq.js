/* Questions of the FAQ page. The same text goes to the page and to its FAQPage data. */
import { tieAll } from './text.js'

export const faq = {
  en: {
    title: 'Slowlight FAQ: battery, games, icons, GNOME, privacy',
    description:
      'Short answers about battery life, games, icons, several screens, GNOME, unsigned programs and privacy in the Slowlight animated wallpapers.',
    heading: 'Questions and answers',
    groups: [['Battery and games', 3], ['Screens and systems', 4], ['Privacy and safety', 3], ['Pictures and your own wallpapers', 2]],
    list: [
      ['Does it drain the battery?', 'On battery it draws one frame a minute by default, so there is next to nothing to drain. You can choose half speed or full speed in the settings.'],
      ['Does it slow down games?', 'A full-screen game covers the desktop, and then the wallpaper on that screen stops completely. It keeps a few textures in graphics memory. If you want that back too, run `slowlight stop`.'],
      ['Do I need a strong graphics card?', 'No. The program measures its own frames and draws a smaller picture when the card works more than a fifth of the time. It needs Metal, DirectX 12, Vulkan or OpenGL.'],
      ['Are my desktop icons still there?', 'Yes on Windows and macOS, where the wallpaper lies under the icons. On Linux it depends on the desktop: some draw their icons together with their own wallpaper. The install guide lists them.'],
      ['Why does it not move on GNOME?', 'GNOME on Wayland gives programs no place behind the icons. Slowlight can export 24 pictures there, which GNOME blends through the day. The light changes, and nothing else moves.'],
      ['Can I have a different wallpaper on each screen?', 'Yes. Add a `[[screen]]` part to the settings file for every screen. The names come from `slowlight screens`.'],
      ['Is there a lock screen or a phone version?', 'No program for them. Each wallpaper has a still in a phone size, and its page can draw a still in any other size.'],
      ['Does it know where I am, for sunrise and sunset?', 'No. You write your sunrise and sunset in the settings; the defaults are 6:30 and 20:00. The program has no network code and asks for no location.'],
      ['Why does my system warn me about the program?', 'The programs are not signed, because a certificate costs money every year. The install guide says what each system shows and what to do. You can compare the SHA-256 checksum of your download or build the program from source.'],
      ['How do I remove it?', 'Run `slowlight autostart off` and `slowlight stop`, then delete the program and the settings folder that `slowlight config` prints. Your previous desktop picture was never changed.'],
      ['Can I use the stills for work?', 'Yes. The stills and the code are under the MIT licence, so commercial use is fine.'],
      ['Can I write my own wallpaper?', 'Yes. A wallpaper is one text file: colours and a function that draws the picture. The page Write your own has an editor that shows the result at once.'],
    ],
  },
  pl: {
    title: 'Pytania o Slowlight: bateria, gry, ikony, GNOME',
    description:
      'Krótkie odpowiedzi o baterii, grach, ikonach, kilku ekranach, GNOME, niepodpisanych programach i prywatności w animowanych tapetach Slowlight.',
    heading: 'Pytania i odpowiedzi',
    groups: [['Bateria i gry', 3], ['Ekrany i systemy', 4], ['Prywatność i bezpieczeństwo', 3], ['Obrazy i własne tapety', 2]],
    list: [
      ['Czy zużywa baterię?', 'Na baterii domyślnie rysuje jedną klatkę na minutę, więc prawie nie ma czego zużywać. W ustawieniach możesz wybrać połowę prędkości albo pełną.'],
      ['Czy spowalnia gry?', 'Gra na pełnym ekranie zasłania pulpit i wtedy tapeta na tym ekranie całkiem staje. W pamięci karty zostaje kilka tekstur. Jeśli chcesz odzyskać i to, wpisz `slowlight stop`.'],
      ['Czy potrzebuję mocnej karty graficznej?', 'Nie. Program mierzy swoje klatki i rysuje mniejszy obraz, gdy karta pracuje dłużej niż jedną piątą czasu. Potrzebuje Metal, DirectX 12, Vulkan albo OpenGL.'],
      ['Czy ikony pulpitu zostają?', 'W Windows i na macOS tak, bo tapeta leży pod ikonami. W Linuksie zależy to od pulpitu: niektóre rysują ikony razem z własną tapetą. Ich lista jest w poradniku instalacji.'],
      ['Dlaczego w GNOME się nie rusza?', 'GNOME na Waylandzie nie daje programom miejsca za ikonami. Slowlight może tam zapisać 24 obrazy, które GNOME płynnie zmienia przez dzień. Zmienia się światło, a nic innego się nie rusza.'],
      ['Czy mogę mieć inną tapetę na każdym ekranie?', 'Tak. Dopisz w pliku ustawień część `[[screen]]` dla każdego ekranu. Nazwy podaje `slowlight screens`.'],
      ['Czy jest wersja na ekran blokady albo telefon?', 'Programu nie ma. Każda tapeta ma obraz w rozmiarze telefonu, a jej strona potrafi narysować obraz w dowolnym innym rozmiarze.'],
      ['Skąd wie, kiedy u mnie wschodzi słońce?', 'Nie wie. Wschód i zachód wpisujesz w ustawieniach; domyślnie to 6:30 i 20:00. Program nie ma kodu sieciowego i nie pyta o położenie.'],
      ['Dlaczego system ostrzega przed programem?', 'Programy nie są podpisane, bo certyfikat kosztuje co roku. Poradnik instalacji mówi, co pokaże każdy system i co zrobić. Możesz porównać sumę SHA-256 pobranego pliku albo zbudować program ze źródeł.'],
      ['Jak go usunąć?', 'Wpisz `slowlight autostart off` i `slowlight stop`, a potem skasuj program i folder ustawień, który wypisuje `slowlight config`. Twój poprzedni obraz pulpitu nie był zmieniany.'],
      ['Czy mogę używać obrazów w pracy?', 'Tak. Obrazy i kod są na licencji MIT, więc użycie komercyjne jest w porządku.'],
      ['Czy mogę napisać własną tapetę?', 'Tak. Tapeta to jeden plik tekstowy: kolory i funkcja, która rysuje obraz. Na stronie Napisz własną jest edytor, który od razu pokazuje wynik.'],
    ],
  },
}

faq.pl = tieAll(faq.pl)
