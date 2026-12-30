/*
 * What the pages say about each wallpaper. `hour` is the light of its still, `night` a second one after dark.
 * `moods` and `colours` (one for each palette, chosen by eye) feed the filters of the gallery.
 */

export const wallpapers = {
  dunes: {
    hour: 18.6,
    night: 22.5,
    moods: ['nature', 'minimal'],
    colours: { erg: 'warm', namib: 'warm', 'white-sands': 'neutral', ash: 'neutral' },
    en: {
      title: 'Dunes: animated desert wallpaper for your desktop',
      description:
        'Wind-cut sand with the light of the real hour. A free animated desert wallpaper for Windows, macOS and Linux, in four palettes, with 4K stills.',
      summary: 'Low sun over wind-cut sand, with a thin veil lifting off the crests.',
      alt: 'Rippled sand dunes with long shadows under a low sun',
      motion: 'Cloud shade crosses the sand in minutes, and a veil of blown grains lifts off the crests.',
      day: 'Shadows are long after sunrise, short at noon and long again before sunset. At night the moonlit sand is blue and the stars are out.',
      how: [
        'The dunes are not a picture. The shader walks along each line of sight until it meets a height field, then walks again towards the sun to see whether that point is in shade.',
        'That walk is expensive, so it is done once a minute and in 32 thin strips, a strip in each frame. The other frames only add moving shade, blown sand and sky.',
      ],
    },
    pl: {
      title: 'Dunes: animowana tapeta z pustynią na pulpit',
      description:
        'Wydmy w świetle prawdziwej godziny. Darmowa animowana tapeta z pustynią na Windows, macOS i Linux: cztery palety i nieruchome obrazy w 4K.',
      summary: 'Niskie słońce nad piaskiem ciętym przez wiatr i cienka smuga pyłu nad grzbietami.',
      alt: 'Pomarszczone wydmy z długimi cieniami pod niskim słońcem',
      motion: 'Cień chmur przechodzi po piasku w kilka minut, a z grzbietów unosi się smuga ziaren.',
      day: 'Cienie są długie po wschodzie, krótkie w południe i znowu długie przed zachodem. Nocą piasek jest niebieski od księżyca, a nad nim widać gwiazdy.',
      how: [
        'Wydmy nie są zdjęciem. Shader idzie wzdłuż linii wzroku, aż trafi na powierzchnię piasku, a potem idzie jeszcze raz w stronę słońca, żeby sprawdzić, czy to miejsce leży w cieniu.',
        'Ta droga jest kosztowna, więc liczy się ją raz na minutę, w 32 wąskich pasach, po jednym na klatkę. Pozostałe klatki dodają tylko ruchomy cień, pył i niebo.',
      ],
    },
  },
  tideline: {
    hour: 9,
    night: 22.5,
    moods: ['nature', 'water'],
    colours: { atlantic: 'blue', baltic: 'green', 'black-sand': 'blue' },
    en: {
      title: 'Tideline: animated beach and sea wallpaper',
      description:
        'Waves seen from above, with foam that runs up the sand and slides back. A free animated sea wallpaper for Windows, macOS and Linux.',
      summary: 'Waves from above, a sheet of foam running up the sand and sliding back.',
      alt: 'Sea from above with nets of white foam washing a sandy beach',
      motion: 'A wave takes about half a minute to arrive. No two of them reach the same height on the sand.',
      day: 'The sea is clear at noon and copper at dusk. After dark the breaking waves glow faintly, as plankton does.',
      how: [
        'Everything follows from one number: the distance from the shore. It gives the depth of the water, the lines of the waves and the dark strip that a wave leaves on the sand.',
        'The foam is a net of cells that stretches while the water runs up and tears while it slides back.',
      ],
    },
    pl: {
      title: 'Tideline: animowana tapeta z morzem i plażą',
      description:
        'Fale widziane z góry i piana, która wbiega na piasek i wraca. Darmowa animowana tapeta z morzem na Windows, macOS i Linux, w trzech paletach.',
      summary: 'Fale widziane z góry i piana, która wbiega na piasek i zsuwa się z powrotem.',
      alt: 'Morze z góry, siatka białej piany na piaszczystej plaży',
      motion: 'Fala dochodzi do brzegu w około pół minuty. Żadne dwie nie sięgają na piasku tak samo wysoko.',
      day: 'W południe woda jest przejrzysta, o zmierzchu miedziana. Po zmroku łamiące się fale lekko świecą, tak jak plankton.',
      how: [
        'Wszystko wynika z jednej liczby: odległości od brzegu. Z niej bierze się głębokość wody, linie fal i ciemny pas, który fala zostawia na piasku.',
        'Piana to siatka komórek, która rozciąga się, gdy woda wbiega na brzeg, i rwie się, gdy z niego spływa.',
      ],
    },
  },
  papercut: {
    hour: 9,
    night: 23,
    moods: ['abstract', 'minimal'],
    colours: { canyon: 'warm', lagoon: 'blue', orchard: 'green', 'paper-white': 'neutral' },
    en: {
      title: 'Papercut: animated paper layers wallpaper',
      description:
        'Nine sheets of cut paper whose shadows follow the hour of the day. A free animated wallpaper for Windows, macOS and Linux, with 4K stills.',
      summary: 'Nine sheets of cut paper; their shadows follow the hour.',
      alt: 'Layers of cut paper in warm colours with soft shadows between them',
      motion: 'The openings in the sheets change shape so slowly that you notice only after a coffee break.',
      day: 'Shadows point away from the sun, long in the morning and short at noon. At night a lamp is lit behind the deepest sheet.',
      how: [
        'Each sheet has its own opening, cut by a slow noise field. A point is in shadow when the sheet above, moved along the light, would still cover it.',
        'The shader goes from the top sheet down and stops at the first one it hits, so most pixels look at only a few of the nine.',
      ],
    },
    pl: {
      title: 'Papercut: animowana tapeta z warstw papieru',
      description:
        'Dziewięć arkuszy wyciętego papieru, których cienie idą za godziną. Darmowa animowana tapeta na Windows, macOS i Linux, z obrazami w 4K.',
      summary: 'Dziewięć arkuszy wyciętego papieru, a ich cienie idą za godziną.',
      alt: 'Warstwy wyciętego papieru w ciepłych kolorach z miękkimi cieniami',
      motion: 'Otwory w arkuszach zmieniają kształt tak wolno, że widać to dopiero po przerwie na kawę.',
      day: 'Cienie padają od słońca: długie rano, krótkie w południe. Nocą za najgłębszym arkuszem pali się lampa.',
      how: [
        'Każdy arkusz ma własny otwór, wycięty przez powolny szum. Punkt leży w cieniu, gdy arkusz nad nim, przesunięty wzdłuż światła, nadal by go zasłaniał.',
        'Shader idzie od górnego arkusza w dół i kończy na pierwszym trafionym, więc większość pikseli sprawdza tylko kilka z dziewięciu.',
      ],
    },
  },
  aurora: {
    hour: 23,
    night: 13,
    moods: ['nature', 'sky', 'water'],
    colours: { tromso: 'green', 'solar-storm': 'red', glacier: 'blue' },
    en: {
      title: 'Aurora: animated northern lights wallpaper',
      description:
        'Curtains of light over a snow ridge, mirrored in a still lake. A free animated northern lights wallpaper for Windows, macOS and Linux.',
      summary: 'Folded curtains of light over a snow ridge, mirrored in a still lake.',
      alt: 'Green northern lights over snowy mountains, reflected in a lake',
      motion: 'The curtains fold and drift over a few minutes. The brightest folds are the ones you see edge on.',
      day: 'By day it is a quiet winter landscape. The lights come up after dusk, together with the stars.',
      how: [
        'A curtain is a wall of light standing on a wandering line. The shader finds where your line of sight crosses the wall and how obliquely it passes through, and that is what makes a fold bright.',
        'The mountains are drawn once a minute; the lake reflects the finished sky.',
      ],
    },
    pl: {
      title: 'Aurora: animowana tapeta z zorzą polarną',
      description:
        'Zasłony światła nad ośnieżonym grzbietem i ich odbicie w jeziorze. Darmowa animowana tapeta z zorzą polarną na Windows, macOS i Linux.',
      summary: 'Pofałdowane zasłony światła nad ośnieżonym grzbietem, odbite w spokojnym jeziorze.',
      alt: 'Zielona zorza polarna nad ośnieżonymi górami, odbita w jeziorze',
      motion: 'Zasłony fałdują się i płyną przez kilka minut. Najjaśniejsze są te fałdy, które widać z boku.',
      day: 'W dzień to spokojny zimowy krajobraz. Światła pojawiają się po zmierzchu, razem z gwiazdami.',
      how: [
        'Zasłona to ściana światła stojąca na wędrującej linii. Shader szuka miejsca, w którym linia wzroku przecina ścianę, i kąta, pod jakim przez nią przechodzi. Od tego kąta zależy jasność fałdy.',
        'Góry rysują się raz na minutę, a jezioro odbija gotowe niebo.',
      ],
    },
  },
  contours: {
    hour: 10,
    night: 23,
    moods: ['abstract', 'minimal'],
    colours: { survey: 'neutral', ink: 'neutral', moss: 'green', blueprint: 'blue' },
    en: {
      title: 'Contours: animated topographic map wallpaper',
      description:
        'A topographic map that never stops forming. A free animated map wallpaper for Windows, macOS and Linux, calm enough to keep under icons.',
      summary: 'A topographic map whose hills rise and sink a few metres a minute.',
      alt: 'Topographic map with contour lines, shaded hills and lakes',
      motion: 'Hills rise and sink where they stand, and lakes fill and drain with them.',
      day: 'The paper is light by day and dark by night, and the shading of the hills turns with the sun.',
      how: [
        'Two noise fields drift in opposite directions, so the land changes without sliding anywhere.',
        'The width of a line is divided by the slope of the land under it. That keeps every contour equally thin on a cliff and on a plain.',
      ],
    },
    pl: {
      title: 'Contours: animowana tapeta z mapą warstwicową',
      description:
        'Mapa warstwicowa, która wciąż się tworzy. Darmowa animowana tapeta na Windows, macOS i Linux, na tyle spokojna, że ikony są czytelne.',
      summary: 'Mapa warstwicowa, na której wzgórza rosną i opadają o kilka metrów na minutę.',
      alt: 'Mapa topograficzna z warstwicami, cieniowanymi wzgórzami i jeziorami',
      motion: 'Wzgórza rosną i opadają w miejscu, a jeziora wypełniają się i znikają razem z nimi.',
      day: 'W dzień papier jest jasny, w nocy ciemny, a cienie wzgórz obracają się za słońcem.',
      how: [
        'Dwa pola szumu płyną w przeciwne strony, dlatego teren się zmienia, ale nigdzie nie odjeżdża.',
        'Grubość linii dzieli się przez nachylenie terenu pod nią. Dzięki temu warstwica jest tak samo cienka na urwisku i na równinie.',
      ],
    },
  },
  pines: {
    hour: 7.3,
    night: 21.5,
    moods: ['nature'],
    colours: { karkonosze: 'warm', redwood: 'warm', taiga: 'violet' },
    en: {
      title: 'Pines: animated misty forest wallpaper',
      description:
        'Ridges of dark trees with mist moving between them. A free animated forest wallpaper for Windows, macOS and Linux, with stills in 4K.',
      summary: 'Ridges of dark trees with mist moving between them.',
      alt: 'Ridges of dark spruce trees fading into morning mist',
      motion: 'Mist pours slowly along the valleys and thins out near the tops of the trees.',
      day: 'Mornings are the mistiest. The colours of dusk stay between the ridges, and at night the moon lights the mist from behind.',
      how: [
        'Eight ridges of trees are drawn once a minute into a layer that keeps, for each pixel, two distances and how the pixel is shared between them.',
        'A normal frame only asks how much mist lies in front of those distances, which is why a forest costs so little.',
      ],
    },
    pl: {
      title: 'Pines: animowana tapeta z lasem we mgle',
      description:
        'Grzbiety ciemnych drzew i mgła, która płynie między nimi. Darmowa animowana tapeta z lasem na Windows, macOS i Linux, z obrazami w 4K.',
      summary: 'Grzbiety ciemnych drzew i mgła, która płynie między nimi.',
      alt: 'Grzbiety ciemnych świerków znikające w porannej mgle',
      motion: 'Mgła powoli płynie dolinami i rzednie przy wierzchołkach drzew.',
      day: 'Najwięcej mgły jest rano. Kolory zmierzchu zostają między grzbietami, a nocą księżyc podświetla mgłę od tyłu.',
      how: [
        'Osiem grzbietów drzew rysuje się raz na minutę do warstwy, która dla każdego piksela pamięta dwie odległości i to, jak piksel dzieli się między nimi.',
        'Zwykła klatka pyta tylko, ile mgły leży przed tymi odległościami, dlatego cały las kosztuje tak mało.',
      ],
    },
  },
  ink: {
    hour: 11,
    night: 23,
    moods: ['abstract', 'water'],
    colours: { indigo: 'blue', sumi: 'neutral', madder: 'red', verdigris: 'green' },
    en: {
      title: 'Ink: animated ink in water wallpaper',
      description:
        'Two inks folding into still water, thin where they stretch and deep where they gather. A free animated wallpaper for Windows, macOS and Linux.',
      summary: 'Two inks folding into still water, thin where they stretch and deep where they gather.',
      alt: 'Dark blue ink spreading in folds through pale water',
      motion: 'The ink turns and folds for four hours before the pattern comes round again.',
      day: 'By day the water is pale and the ink dark. After dark the water is black and the ink carries the light.',
      how: [
        'Every pixel asks where its water came from, by walking backwards through a turning flow. Then it reads how much ink was there.',
        'Light is absorbed the way a real dye does it, so thin ink is tinted, thick ink is deep, and two inks mix like filters rather than like paint.',
      ],
    },
    pl: {
      title: 'Ink: animowana tapeta z atramentem w wodzie',
      description:
        'Dwa atramenty układają się w fałdy w spokojnej wodzie. Darmowa animowana tapeta na Windows, macOS i Linux, w czterech paletach i w 4K.',
      summary: 'Dwa atramenty w spokojnej wodzie: rzadkie tam, gdzie się rozciągają, i głębokie tam, gdzie się zbierają.',
      alt: 'Granatowy atrament rozchodzący się fałdami w jasnej wodzie',
      motion: 'Atrament obraca się i fałduje przez cztery godziny, zanim wzór wróci do początku.',
      day: 'W dzień woda jest jasna, a atrament ciemny. Po zmroku woda jest czarna i to atrament niesie światło.',
      how: [
        'Każdy piksel pyta, skąd przypłynęła jego woda: cofa się wzdłuż wirującego prądu i czyta, ile atramentu tam było.',
        'Światło jest pochłaniane tak, jak robi to prawdziwy barwnik. Cienki atrament tylko barwi, gruby jest głęboki, a dwa kolory mieszają się jak filtry, nie jak farba.',
      ],
    },
  },
  meadow: {
    hour: 18.8,
    night: 22,
    moods: ['nature', 'sky'],
    colours: { june: 'green', heather: 'violet', barley: 'warm' },
    en: {
      title: 'Meadow: animated grass and fireflies wallpaper',
      description:
        'Wind walking over long grass, seed heads by day and fireflies after dark. A free animated wallpaper for Windows, macOS and Linux.',
      summary: 'Gusts crossing long grass, seed heads by day and fireflies after dark.',
      alt: 'Long grass bending in the wind in evening light',
      motion: 'A gust bends every row in turn, so you can watch the wind cross the whole field.',
      day: 'Seed heads catch the low sun in the evening. After dark the grass is still and fireflies blink over it.',
      how: [
        'Rows of blades are drawn from the front to the back, and a pixel stops as soon as a blade covers it.',
        'One field of wind bends all the rows. That is why the gusts read as wind and not as grass that wiggles.',
      ],
    },
    pl: {
      title: 'Meadow: animowana tapeta z trawą i świetlikami',
      description:
        'Wiatr idący przez wysoką trawę, kłosy w dzień i świetliki po zmroku. Darmowa animowana tapeta z łąką na Windows, macOS i Linux.',
      summary: 'Podmuchy w wysokiej trawie, kłosy w dzień i świetliki po zmroku.',
      alt: 'Wysoka trawa pochylona przez wiatr w wieczornym świetle',
      motion: 'Podmuch pochyla po kolei każdy rząd, więc widać, jak wiatr przechodzi przez całą łąkę.',
      day: 'Wieczorem kłosy łapią niskie słońce. Po zmroku trawa cichnie, a nad nią migają świetliki.',
      how: [
        'Rzędy źdźbeł rysują się od przodu do tyłu, a piksel kończy pracę, gdy tylko zasłoni go źdźbło.',
        'Wszystkie rzędy pochyla jedno pole wiatru. Dlatego widać podmuchy, a nie trawę, która się wierci.',
      ],
    },
  },
  rain: {
    hour: 22,
    night: 12,
    moods: ['city', 'water'],
    colours: { city: 'blue', harbour: 'green', 'neon-arcade': 'violet' },
    en: {
      title: 'Rain: animated rain on window wallpaper',
      description:
        'Drops running down a misted window above a street at night. A free animated rain wallpaper for Windows, macOS and Linux, without sound.',
      summary: 'Drops running down a misted window, each one holding the street upside down.',
      alt: 'Raindrops on a misted window with blurred street lights behind',
      motion: 'Small drops gather, a heavy one lets go and wipes a clear path, and the mist closes over it.',
      day: 'By day the street is grey and soft. After dark the lamps and tail lights come on.',
      how: [
        'The street is only discs of light, which is what a street is when it is out of focus.',
        'The glass is covered with mist. A drop wipes it away and works as a small lens, so the street inside it is upside down, as in a real drop.',
      ],
    },
    pl: {
      title: 'Rain: animowana tapeta z deszczem na szybie',
      description:
        'Krople spływające po zaparowanej szybie nad nocną ulicą. Darmowa animowana tapeta z deszczem na Windows, macOS i Linux, bez dźwięku.',
      summary: 'Krople spływają po zaparowanej szybie, a w każdej widać ulicę do góry nogami.',
      alt: 'Krople deszczu na zaparowanej szybie i rozmyte światła ulicy',
      motion: 'Małe krople się zbierają, ciężka rusza w dół i wyciera czystą smugę, a para zaraz ją zasłania.',
      day: 'W dzień ulica jest szara i miękka. Po zmroku zapalają się latarnie i światła aut.',
      how: [
        'Ulica to same krążki światła, bo tak właśnie wygląda ulica poza ostrością.',
        'Szybę pokrywa para. Kropla ją wyciera i działa jak mała soczewka, więc ulica w jej wnętrzu stoi do góry nogami, tak jak w prawdziwej kropli.',
      ],
    },
  },
  polaris: {
    hour: 23.5,
    night: 12,
    moods: ['sky', 'minimal'],
    colours: { observatory: 'blue', 'copper-plate': 'warm', cyanotype: 'blue' },
    en: {
      title: 'Polaris: animated night sky wallpaper',
      description:
        'Stars circling the pole at their real speed, and an engraved star chart by day. A free animated wallpaper for Windows, macOS and Linux.',
      summary: 'Stars circling the pole at their real speed, and an engraved chart of them by day.',
      alt: 'Night sky with the Milky Way over a line of dark trees',
      motion: 'The sky turns once in 23 hours and 56 minutes, exactly as the real one does. Leave for lunch and it has moved.',
      day: 'By day the same stars become an engraved chart on paper, still turning with the real sky.',
      how: [
        'The angle of the sky is the Earth rotation angle for this second, from the formula that astronomers use. It needs only your clock, not your location.',
        'The stars themselves are invented, so please do not navigate by them.',
      ],
    },
    pl: {
      title: 'Polaris: animowana tapeta z nocnym niebem',
      description:
        'Gwiazdy krążą wokół bieguna w prawdziwym tempie, a w dzień stają się rytowaną mapą nieba. Darmowa animowana tapeta na Windows, macOS i Linux.',
      summary: 'Gwiazdy krążą wokół bieguna w prawdziwym tempie, a w dzień stają się rytowaną mapą.',
      alt: 'Nocne niebo z Drogą Mleczną nad linią ciemnych drzew',
      motion: 'Niebo obraca się raz na 23 godziny i 56 minut, dokładnie tak jak prawdziwe. Wrócisz z obiadu i będzie przesunięte.',
      day: 'W dzień te same gwiazdy stają się mapą rytowaną na papierze, która dalej obraca się z prawdziwym niebem.',
      how: [
        'Kąt nieba to kąt obrotu Ziemi w tej sekundzie, z wzoru używanego przez astronomów. Potrzebny jest tylko zegar, nie położenie.',
        'Same gwiazdy są zmyślone, więc proszę według nich nie nawigować.',
      ],
    },
  },
}

export const order = Object.keys(wallpapers)
export const name = (id) => id[0].toUpperCase() + id.slice(1)
