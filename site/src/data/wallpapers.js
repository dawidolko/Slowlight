/*
 * What the pages say about each wallpaper. `hour` is the light of its still, `night` a second one,
 * which is after dark unless the first already is.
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
  riverside: {
    hour: 22,
    night: 19.4,
    moods: ['city', 'water'],
    colours: { 'harbour-steel': 'blue', brick: 'warm', jade: 'green' },
    en: {
      title: 'Riverside: animated city skyline wallpaper',
      description:
        'A city across a river whose windows light up in the evening and go out one by one at night. Free animated skyline for Windows, macOS and Linux.',
      summary: 'A city across a river, where the windows light up and go out with the hour.',
      alt: 'City skyline at night with a suspension bridge and lights reflected in a river',
      motion: 'Cars cross the bridge, the river breaks the lights into long strokes, and thin cloud passes behind the towers.',
      day: 'Windows come on after five, about half of them are lit at nine, and few are left at three in the morning. Some wake before six.',
      how: [
        'Every window has a number that says when its people go to sleep. A frame compares it with the hour, so the city never blinks at random.',
        'The buildings are drawn once a minute. The river shows the same picture upside down, taken at four heights and mixed, which makes the lights long as on real water.',
      ],
    },
    pl: {
      title: 'Riverside: animowana tapeta z panoramą miasta',
      description:
        'Miasto za rzeką, w którym okna zapalają się wieczorem i gasną po kolei w nocy. Darmowa animowana panorama na Windows, macOS i Linux.',
      summary: 'Miasto za rzeką, w którym okna zapalają się i gasną zgodnie z godziną.',
      alt: 'Panorama miasta nocą z mostem wiszącym i światłami odbitymi w rzece',
      motion: 'Auta jadą przez most, rzeka rozciąga światła w długie smugi, a za wieżowcami przesuwa się cienka chmura.',
      day: 'Okna zapalają się po piątej, o dziewiątej świeci około połowa, a o trzeciej w nocy zostaje kilka. Niektóre budzą się przed szóstą.',
      how: [
        'Każde okno ma liczbę, która mówi, kiedy jego mieszkańcy idą spać. Klatka porównuje ją z godziną, więc miasto nigdy nie miga przypadkowo.',
        'Budynki rysują się raz na minutę. Rzeka pokazuje ten sam obraz do góry nogami, wzięty z czterech wysokości i zmieszany, przez co światła są długie jak na prawdziwej wodzie.',
      ],
    },
  },
  pond: {
    hour: 11,
    night: 23,
    moods: ['water', 'nature'],
    colours: { 'june-garden': 'green', lotus: 'red', october: 'warm' },
    en: {
      title: 'Pond: animated koi and water lily wallpaper',
      description:
        'Lily pads and carp seen from above. The flowers open in the morning and close for the night. Free animated wallpaper for Windows, macOS, Linux.',
      summary: 'Lily pads and carp from above; the flowers close for the night.',
      alt: 'Lily pads with white flowers and orange carp in green water, seen from above',
      motion: 'Carp swim slow loops under the pads, the pads lean with the water, and a ring spreads where something touched the surface.',
      day: 'The flowers are open by day, half closed at dusk and shut at night, when the moon lies in the water.',
      how: [
        'A pad is a circle with a notch, placed on a loose grid that is empty in the middle, so the centre of your screen stays calm.',
        'A carp is one curve from nose to tail. The swing grows towards the tail, which is all that a fish needs to look alive.',
      ],
    },
    pl: {
      title: 'Pond: animowana tapeta z karpiami i liliami',
      description:
        'Liście lilii i karpie widziane z góry. Kwiaty otwierają się rano i zamykają na noc. Darmowa animowana tapeta na Windows, macOS i Linux.',
      summary: 'Liście lilii i karpie z góry; kwiaty zamykają się na noc.',
      alt: 'Liście lilii z białymi kwiatami i pomarańczowe karpie w zielonej wodzie, widok z góry',
      motion: 'Karpie krążą powoli pod liśćmi, liście kołyszą się z wodą, a tam, gdzie coś dotknęło powierzchni, rozchodzi się krąg.',
      day: 'W dzień kwiaty są otwarte, o zmierzchu przymknięte, a w nocy zamknięte, gdy w wodzie leży księżyc.',
      how: [
        'Liść to koło z wycięciem na luźnej siatce, która jest pusta w środku, więc środek ekranu zostaje spokojny.',
        'Karp to jedna krzywa od nosa do ogona. Wychylenie rośnie ku ogonowi i to wystarcza, żeby ryba wyglądała na żywą.',
      ],
    },
  },
  windowlight: {
    hour: 17.6,
    night: 23,
    moods: ['minimal'],
    colours: { plaster: 'neutral', terracotta: 'warm', sage: 'green' },
    en: {
      title: 'Windowlight: minimal animated wallpaper',
      description:
        'The light of a window crosses a plain wall with the sun, with the shadow of a branch. A free minimal wallpaper for Windows, macOS and Linux.',
      summary: 'The light of a window crossing a plain wall through the day.',
      alt: 'Warm light of a window with the shadow of leaves on a wall beside a vase',
      motion: 'The branch outside moves in the wind and dust drifts in the light. At night a car passes now and then and its lamps sweep the wall.',
      day: 'In the morning the light falls on one side, at noon it is small and straight, and in the evening it is long and orange on the other. After dark a street lamp stays.',
      how: [
        'There is no window in the picture, only its light. The shape leans with the place of the sun and gets a softer edge as the sun goes down.',
        'The plaster, the shelf and the vase are drawn once a minute. A frame moves only the leaves and the dust.',
      ],
    },
    pl: {
      title: 'Windowlight: minimalistyczna animowana tapeta',
      description:
        'Światło okna idzie po gładkiej ścianie razem ze słońcem, z cieniem gałęzi. Darmowa minimalistyczna tapeta na Windows, macOS i Linux.',
      summary: 'Światło okna, które przez cały dzień wędruje po gładkiej ścianie.',
      alt: 'Ciepłe światło okna z cieniem liści na ścianie obok wazonu',
      motion: 'Gałąź za oknem rusza się na wietrze, a w świetle unosi się kurz. Nocą co jakiś czas przejeżdża auto i jego lampy omiatają ścianę.',
      day: 'Rano światło pada z jednej strony, w południe jest małe i proste, a wieczorem długie i pomarańczowe po drugiej. Po zmroku zostaje latarnia.',
      how: [
        'Na obrazie nie ma okna, jest tylko jego światło. Kształt pochyla się zgodnie z położeniem słońca, a jego brzeg mięknie, gdy słońce się zniża.',
        'Tynk, półka i wazon rysują się raz na minutę. Klatka porusza tylko liście i kurz.',
      ],
    },
  },
  pleat: {
    hour: 18.9,
    night: 23,
    moods: ['abstract', 'minimal'],
    colours: { porcelain: 'neutral', tangerine: 'warm', 'lagoon-paper': 'blue', ultraviolet: 'violet' },
    en: {
      title: 'Pleat: abstract folded paper animated wallpaper',
      description:
        'One sheet of folded paper that opens and closes as slowly as breath, lit by the sun of your hour. Free abstract wallpaper for every desktop.',
      summary: 'A folded sheet that opens and closes as slowly as breath.',
      alt: 'Folded paper in a zigzag pattern with light and violet sides',
      motion: 'A wave goes through the folds, so some open while others close. It takes most of a minute.',
      day: 'The sun decides which side of a fold is bright, so the pattern turns over between morning and evening. At night lamps wander behind the paper.',
      how: [
        'The pattern is a real fold that is used to pack maps and solar panels. Each side of it is one flat facet with one direction.',
        'The shader finds the facet of a pixel with two divisions, so there is nothing to search and no layer to keep.',
      ],
    },
    pl: {
      title: 'Pleat: animowana tapeta ze składanym papierem',
      description:
        'Jeden arkusz złożonego papieru, który otwiera się i zamyka powoli jak oddech, w świetle Twojej godziny. Darmowa abstrakcyjna tapeta.',
      summary: 'Złożony arkusz, który otwiera się i zamyka powoli jak oddech.',
      alt: 'Papier złożony w zygzak z jasnymi i fioletowymi ściankami',
      motion: 'Przez zagięcia idzie fala, więc jedne się otwierają, gdy inne się zamykają. Trwa to prawie minutę.',
      day: 'Słońce decyduje, która ścianka jest jasna, więc wzór odwraca się między rankiem a wieczorem. Nocą za papierem wędrują lampy.',
      how: [
        'Wzór to prawdziwe złożenie, którym pakuje się mapy i panele słoneczne. Każda jego ścianka jest płaska i ma jeden kierunek.',
        'Shader znajduje ściankę piksela dwoma dzieleniami, więc niczego nie szuka i nie trzyma żadnej warstwy.',
      ],
    },
  },
  beacon: {
    hour: 19.7,
    night: 23,
    moods: ['water', 'nature', 'sky'],
    colours: { 'atlantic-coast': 'violet', 'copper-evening': 'warm', northern: 'blue' },
    en: {
      title: 'Beacon: animated lighthouse wallpaper',
      description:
        'A lighthouse on a headland that turns its beam through the sea mist after dark. Free animated sea wallpaper for Windows, macOS and Linux.',
      summary: 'A lighthouse turning its beam through the sea mist after dark.',
      alt: 'Red and white lighthouse on a cliff above a calm sea at sunset',
      motion: 'The swell rolls in under slow clouds. After dark the lamp needs 26 seconds for one turn, and its light runs over the water.',
      day: 'By day the lamp is off and the sun crosses the sky. The windows of the house light up at dusk and go out after midnight.',
      how: [
        'The beam is two cones seen from the side. They grow short when they point at you, and the mist decides how much of them you see.',
        'The lamp turns slowly on purpose. A real one is faster, but a wallpaper should not call you.',
      ],
    },
    pl: {
      title: 'Beacon: animowana tapeta z latarnią morską',
      description:
        'Latarnia na przylądku, która po zmroku obraca snop światła w morskiej mgle. Darmowa animowana tapeta z morzem na Windows, macOS i Linux.',
      summary: 'Latarnia morska, która po zmroku obraca snop światła w morskiej mgle.',
      alt: 'Biało-czerwona latarnia na klifie nad spokojnym morzem o zachodzie słońca',
      motion: 'Fale przychodzą pod powolnymi chmurami. Po zmroku lampa obraca się raz na 26 sekund, a jej światło biegnie po wodzie.',
      day: 'W dzień lampa jest zgaszona, a słońce idzie po niebie. Okna domu zapalają się o zmierzchu i gasną po północy.',
      how: [
        'Snop to dwa stożki widziane z boku. Skracają się, gdy celują w Ciebie, a mgła decyduje, ile z nich widać.',
        'Lampa celowo obraca się powoli. Prawdziwa jest szybsza, ale tapeta nie powinna Cię wołać.',
      ],
    },
  },
  fluted: {
    hour: 19.2,
    night: 23,
    moods: ['abstract', 'minimal'],
    colours: { apricot: 'warm', 'sea-glass': 'green', mulberry: 'violet', smoke: 'neutral' },
    en: {
      title: 'Fluted: sunset behind ribbed glass wallpaper',
      description:
        'The sun of your hour behind a pane of ribbed glass, split into soft strips of light. A calm animated wallpaper for Windows, macOS and Linux.',
      summary: 'The sun of this hour seen through a pane of ribbed glass.',
      alt: 'A low sun over a dark horizon, broken into vertical strips by ribbed glass',
      motion: 'The horizon and a second, softer light drift behind the glass. The strips change so slowly that you notice it only after a while.',
      day: 'The sun stands at its real height and crosses the glass from left to right. After dark a smaller moon takes its place.',
      how: [
        'Behind the glass there are only a sky, a horizon and the sun. Every rib looks at them from a slightly different place, and that alone breaks the disc into strips.',
        'The glass costs one division for a pixel and the view behind it is read three times, so this is one of the lightest scenes.',
      ],
    },
    pl: {
      title: 'Fluted: zachód słońca za ryflowanym szkłem',
      description:
        'Słońce z Twojej godziny za taflą ryflowanego szkła, rozbite na miękkie pasy światła. Spokojna animowana tapeta na Windows, macOS i Linux.',
      summary: 'Słońce o tej godzinie widziane przez ryflowane szkło.',
      alt: 'Niskie słońce nad ciemnym horyzontem, rozbite przez ryflowane szkło na pionowe pasy',
      motion: 'Za szkłem przesuwają się horyzont i drugie, łagodniejsze światło. Pasy zmieniają się tak wolno, że widać to dopiero po chwili.',
      day: 'Słońce stoi na swojej prawdziwej wysokości i przechodzi przez szkło od lewej do prawej. Po zmroku zastępuje je mniejszy księżyc.',
      how: [
        'Za szkłem są tylko niebo, horyzont i słońce. Każdy prążek patrzy na nie z trochę innego miejsca i już samo to rozbija tarczę na pasy.',
        'Szkło kosztuje jedno dzielenie na piksel, a widok za nim jest czytany trzy razy, więc to jedna z najlżejszych scen.',
      ],
    },
  },
  orrery: {
    hour: 22.5,
    night: 13,
    moods: ['minimal', 'sky'],
    colours: { brass: 'warm', 'midnight-ink': 'blue', clay: 'warm' },
    en: {
      title: 'Orrery: animated solar system wallpaper',
      description:
        'Eight planets on fine rings, where one second is one day. A quiet animated solar system for the desktop of Windows, macOS and Linux.',
      summary: 'Eight planets on their rings, where one second is one day.',
      alt: 'Planets on thin tilted rings around a glowing sun on a dark ground',
      motion: 'The Earth needs about six minutes for a round, Mercury a minute and a half, and Neptune more than sixteen hours.',
      day: 'By day the machine is drawn in ink on paper. In the evening the paper darkens, and at night the sun of the model lights the planets.',
      how: [
        'The years of the planets have their true proportions. Their sizes and distances do not: at a true scale you would see only the sun.',
        'The rings are ellipses drawn from a formula, so they stay thin and sharp on every screen.',
      ],
    },
    pl: {
      title: 'Orrery: animowana tapeta z Układem Słonecznym',
      description:
        'Osiem planet na cienkich pierścieniach, gdzie jedna sekunda to jeden dzień. Spokojny animowany Układ Słoneczny na Windows, macOS i Linux.',
      summary: 'Osiem planet na swoich orbitach, gdzie jedna sekunda to jeden dzień.',
      alt: 'Planety na cienkich, pochylonych pierścieniach wokół świecącego słońca na ciemnym tle',
      motion: 'Ziemia okrąża słońce w około sześć minut, Merkury w półtorej, a Neptun potrzebuje ponad szesnastu godzin.',
      day: 'W dzień model jest narysowany tuszem na papierze. Wieczorem papier ciemnieje, a w nocy planety oświetla słońce modelu.',
      how: [
        'Lata planet mają prawdziwe proporcje. Rozmiary i odległości już nie: w prawdziwej skali byłoby widać tylko słońce.',
        'Pierścienie to elipsy liczone ze wzoru, więc na każdym ekranie są cienkie i ostre.',
      ],
    },
  },
  kelp: {
    hour: 13,
    night: 22.5,
    moods: ['water', 'nature'],
    colours: { pacific: 'green', 'amber-forest': 'warm', 'violet-reef': 'violet' },
    en: {
      title: 'Kelp: animated underwater forest wallpaper',
      description:
        'A kelp forest with shafts of sun by day and glowing plankton at night. Free animated underwater wallpaper for Windows, macOS and Linux.',
      summary: 'A forest under water, with shafts of sun by day and glowing plankton at night.',
      alt: 'Tall kelp under water with rays of sunlight falling from the surface',
      motion: 'All stalks bend with one slow current, a school of small fish passes, and the light from the surface wanders between them.',
      day: 'The rays lean with the sun, long and golden in the evening. After dark the water goes nearly black and the plankton lights up.',
      how: [
        'The forest has three depths. The far one is pale and soft, the near one is dark and sharp, and the rays fall between them.',
        'Each stalk knows the few blades close to a pixel and skips the rest, which keeps so many leaves cheap.',
      ],
    },
    pl: {
      title: 'Kelp: animowana tapeta z podwodnym lasem',
      description:
        'Las wodorostów ze smugami słońca w dzień i świecącym planktonem w nocy. Darmowa animowana tapeta podwodna na Windows, macOS i Linux.',
      summary: 'Podwodny las ze smugami słońca w dzień i świecącym planktonem w nocy.',
      alt: 'Wysokie wodorosty pod wodą i promienie słońca padające od powierzchni',
      motion: 'Wszystkie łodygi gną się w jednym powolnym prądzie, przepływa ławica małych ryb, a światło z powierzchni wędruje między nimi.',
      day: 'Promienie pochylają się razem ze słońcem, wieczorem są długie i złote. Po zmroku woda robi się prawie czarna i zapala się plankton.',
      how: [
        'Las ma trzy głębie. Daleka jest blada i miękka, bliska ciemna i ostra, a promienie padają pomiędzy nimi.',
        'Każda łodyga sprawdza tylko kilka liści blisko piksela i pomija resztę, dlatego tak dużo liści kosztuje niewiele.',
      ],
    },
  },
  cloudsea: {
    hour: 19,
    night: 23,
    moods: ['sky', 'nature'],
    colours: { 'clear-morning': 'blue', 'rose-altitude': 'violet', slate: 'neutral' },
    en: {
      title: 'Cloudsea: animated wallpaper above the clouds',
      description:
        'Banks of cloud roll past two snowy peaks, seen from above the weather. Free animated sky wallpaper for Windows, macOS and Linux.',
      summary: 'Banks of cloud rolling past two peaks, seen from above the weather.',
      alt: 'Two snowy peaks standing out of a sea of clouds at sunset',
      motion: 'Ten banks of cloud roll at their own speed, the near ones faster. The peaks are the only thing that stands still.',
      day: 'The sun climbs over the peaks and changes the side that is lit. At sunset the clouds turn pink, and at night the moon and the stars stay.',
      how: [
        'The edge of every bank is made of rounded bumps with sharp creases between them, and it changes as it moves.',
        'The banks are drawn from the front to the back, and most pixels are full after one or two. The peaks are drawn once a minute, because rock does not hurry.',
      ],
    },
    pl: {
      title: 'Cloudsea: animowana tapeta nad chmurami',
      description:
        'Ławice chmur płyną obok dwóch ośnieżonych szczytów, widziane znad pogody. Darmowa animowana tapeta z niebem na Windows, macOS i Linux.',
      summary: 'Ławice chmur płynące obok dwóch szczytów, widziane znad pogody.',
      alt: 'Dwa ośnieżone szczyty wystające z morza chmur o zachodzie słońca',
      motion: 'Dziesięć ławic chmur płynie własnym tempem, bliższe szybciej. Tylko szczyty stoją w miejscu.',
      day: 'Słońce wznosi się nad szczytami i zmienia oświetloną stronę. O zachodzie chmury różowieją, a w nocy zostają księżyc i gwiazdy.',
      how: [
        'Krawędź każdej ławicy składa się z okrągłych kłębów z ostrymi zagłębieniami i zmienia się w ruchu.',
        'Ławice rysują się od przodu do tyłu i większość pikseli jest pełna po jednej lub dwóch. Szczyty rysują się raz na minutę, bo skała się nie spieszy.',
      ],
    },
  },
  hearth: {
    hour: 20.6,
    night: 13,
    moods: ['nature', 'city'],
    colours: { 'blue-hour': 'blue', alpenglow: 'violet', evergreen: 'green' },
    en: {
      title: 'Hearth: animated snowy village wallpaper',
      description:
        'A mountain village in falling snow, whose windows go out one after another. Free animated winter wallpaper for Windows, macOS and Linux.',
      summary: 'A snowed-in village whose windows go out one after another.',
      alt: 'Wooden houses and firs on a snowy hillside at dusk, with warm light in the windows',
      motion: 'Snow falls in four depths, smoke leans in the wind above the chimneys, and the light in the windows flickers a little.',
      day: 'The windows light up in the late afternoon and warm the snow under them. After ten they go out one by one, and a few wake before dawn.',
      how: [
        'Houses, firs and hills are drawn once a minute, with a number in every window that says when it goes dark.',
        'A frame adds only the snow, the smoke and the light, so a whole village costs little.',
      ],
    },
    pl: {
      title: 'Hearth: animowana tapeta z zimową wioską',
      description:
        'Górska wioska w padającym śniegu, w której okna gasną jedno po drugim. Darmowa animowana tapeta zimowa na Windows, macOS i Linux.',
      summary: 'Zasypana śniegiem wioska, w której okna gasną jedno po drugim.',
      alt: 'Drewniane domy i jodły na ośnieżonym zboczu o zmierzchu, z ciepłym światłem w oknach',
      motion: 'Śnieg pada na czterech głębokościach, dym nad kominami pochyla się na wietrze, a światło w oknach lekko drży.',
      day: 'Okna zapalają się późnym popołudniem i ogrzewają śnieg pod sobą. Po dziesiątej gasną po kolei, a kilka budzi się przed świtem.',
      how: [
        'Domy, jodły i zbocza rysują się raz na minutę, a każde okno ma liczbę, która mówi, kiedy zgaśnie.',
        'Klatka dodaje tylko śnieg, dym i światło, więc cała wioska kosztuje niewiele.',
      ],
    },
  },
  downtown: {
    hour: 21.4,
    night: 13,
    moods: ['city'],
    colours: { limestone: 'neutral', adobe: 'warm', 'blueprint-mint': 'green' },
    en: {
      title: 'Downtown: isometric city wallpaper that moves',
      description:
        'City blocks from above with calm traffic, small parks and windows that follow the hour. Free animated city wallpaper for Windows, macOS and Linux.',
      summary: 'City blocks from above, with calm traffic and windows that follow the hour.',
      alt: 'Blocks of a city seen from above at night, with lit windows and cars on the streets',
      motion: 'Cars cross the city at one calm speed, and the shade of a cloud passes over the roofs.',
      day: 'The shadows of the houses turn with the sun. In the evening the street lamps and the windows come on, and most people sleep by two.',
      how: [
        'The cars on crossing streets are half a block apart, so everyone arrives at a free corner and nobody ever has to stop.',
        'Houses, trees and shadows are drawn once a minute. A frame moves only the cars and the light.',
      ],
    },
    pl: {
      title: 'Downtown: animowana tapeta z miastem z góry',
      description:
        'Kwartały miasta z góry ze spokojnym ruchem, małymi parkami i oknami zgodnymi z godziną. Darmowa animowana tapeta na Windows, macOS i Linux.',
      summary: 'Kwartały miasta z góry, ze spokojnym ruchem i oknami zgodnymi z godziną.',
      alt: 'Kwartały miasta widziane z góry nocą, z oświetlonymi oknami i autami na ulicach',
      motion: 'Auta jadą przez miasto jednym spokojnym tempem, a po dachach przesuwa się cień chmury.',
      day: 'Cienie domów obracają się ze słońcem. Wieczorem zapalają się latarnie i okna, a przed drugą większość ludzi już śpi.',
      how: [
        'Auta na krzyżujących się ulicach dzieli pół kwartału, więc każde trafia na wolne skrzyżowanie i żadne nie musi stawać.',
        'Domy, drzewa i cienie rysują się raz na minutę. Klatka przesuwa tylko auta i światło.',
      ],
    },
  },
  lanterns: {
    hour: 20.4,
    night: 13,
    moods: ['water', 'minimal'],
    colours: { 'first-light': 'blue', plum: 'violet', bamboo: 'green' },
    en: {
      title: 'Lanterns: floating paper lanterns wallpaper',
      description:
        'Paper lanterns drift down a slow river and light up when the evening comes. Free animated night wallpaper for Windows, macOS and Linux.',
      summary: 'Paper lanterns drifting down a river, lit when the evening comes.',
      alt: 'Glowing paper lanterns floating on a dark river at dusk, with their light on the water',
      motion: 'The lanterns drift with one current and sway a little. Their light breaks on the ripples, and mist moves along the far shore.',
      day: 'By day they are only folded paper on blue water. The candles are lit one by one at dusk and burn until the morning.',
      how: [
        'Each lantern has a place on a flat river in perspective, so near ones are large and pass sooner than those far away.',
        'The light on the water is one soft line under each lantern, bent by the same ripples that bend the picture of the shore.',
      ],
    },
    pl: {
      title: 'Lanterns: tapeta z lampionami na rzece',
      description:
        'Papierowe lampiony płyną powolną rzeką i zapalają się, gdy przychodzi wieczór. Darmowa animowana tapeta nocna na Windows, macOS i Linux.',
      summary: 'Papierowe lampiony płynące rzeką, zapalane wraz z wieczorem.',
      alt: 'Świecące papierowe lampiony na ciemnej rzece o zmierzchu i ich światło na wodzie',
      motion: 'Lampiony płyną z jednym prądem i lekko się kołyszą. Ich światło łamie się na falach, a przy dalekim brzegu przesuwa się mgła.',
      day: 'W dzień to tylko złożony papier na niebieskiej wodzie. Świece zapalają się po kolei o zmierzchu i palą się do rana.',
      how: [
        'Każdy lampion ma swoje miejsce na płaskiej rzece w perspektywie, więc bliskie są duże i mijają szybciej niż dalekie.',
        'Światło na wodzie to jedna miękka smuga pod każdym lampionem, wygięta przez te same fale, które wyginają odbicie brzegu.',
      ],
    },
  },
  mobile: {
    hour: 10,
    night: 23,
    moods: ['abstract', 'minimal'],
    colours: { studio: 'red', sorbet: 'warm', monochrome: 'neutral', grove: 'green' },
    en: {
      title: 'Mobile: hanging shapes wallpaper with shadows',
      description:
        'Coloured shapes on thin wires turn slowly before a sunlit wall, with real shadows. A minimal animated wallpaper for Windows, macOS and Linux.',
      summary: 'Coloured shapes on wires, turning slowly before a sunlit wall.',
      alt: 'Red, blue and yellow shapes hanging on thin wires, with their shadows on a pale wall',
      motion: 'Every rod turns at its own pace, so the shapes pass each other in an order that does not come back for hours.',
      day: 'The shadows lie where the sun of the hour puts them, long to the side in the morning and low at noon. At night the wall is lit faintly from one side.',
      how: [
        'Five rods hang one under another. A rod seen from the side looks shorter as it turns, and the shapes at its ends grow and shrink.',
        'The shadow is the same mobile drawn twice more with soft edges, moved away from the sun.',
      ],
    },
    pl: {
      title: 'Mobile: tapeta z wiszącymi kształtami i cieniem',
      description:
        'Kolorowe kształty na cienkich drutach obracają się wolno przed oświetloną ścianą. Minimalistyczna animowana tapeta na Windows, macOS i Linux.',
      summary: 'Kolorowe kształty na drutach, obracające się wolno przed oświetloną ścianą.',
      alt: 'Czerwone, niebieskie i żółte kształty na cienkich drutach i ich cienie na jasnej ścianie',
      motion: 'Każdy pręt obraca się własnym tempem, więc kształty mijają się w kolejności, która nie wraca przez wiele godzin.',
      day: 'Cienie leżą tam, gdzie kładzie je słońce o tej godzinie: rano długie i z boku, w południe nisko. W nocy ściana jest słabo oświetlona z jednej strony.',
      how: [
        'Pięć prętów wisi jeden pod drugim. Obracający się pręt wydaje się krótszy, a kształty na jego końcach rosną i maleją.',
        'Cień to ten sam mobil narysowany jeszcze dwa razy z miękkimi krawędziami i odsunięty od słońca.',
      ],
    },
  },
  raked: {
    hour: 17.8,
    night: 22.5,
    moods: ['minimal', 'nature'],
    colours: { 'white-gravel': 'neutral', 'river-sand': 'warm', 'blue-slate': 'blue' },
    en: {
      title: 'Raked: animated Japanese rock garden wallpaper',
      description:
        'Combed gravel around mossy stones, where the low sun draws every line. A quiet animated zen garden for Windows, macOS and Linux.',
      summary: 'A dry garden of combed gravel and stones, where the low sun draws every line.',
      alt: 'Gravel raked in rings around mossy stones, seen from above in warm low light',
      motion: 'A leaf comes down now and then and its shadow meets it on the ground. The shade of a cloud passes.',
      day: 'At noon the lines are nearly flat. Towards the evening the sun is low and every ridge of the rake throws a shadow. After dark a stone lantern glows outside the picture.',
      how: [
        'Near the stones the lines follow their outline, elsewhere they run along the garden, as a real rake would draw them.',
        'Gravel, stones and shadows are drawn once a minute. A frame adds four leaves, so this scene is almost free.',
      ],
    },
    pl: {
      title: 'Raked: animowana tapeta z ogrodem zen',
      description:
        'Grabiony żwir wokół omszałych kamieni, na którym niskie słońce rysuje każdą linię. Spokojny animowany ogród zen na Windows, macOS i Linux.',
      summary: 'Suchy ogród z grabionego żwiru i kamieni, w którym niskie słońce rysuje każdą linię.',
      alt: 'Żwir zagrabiony w kręgi wokół omszałych kamieni, widziany z góry w ciepłym, niskim świetle',
      motion: 'Co jakiś czas spada liść, a na ziemi czeka na niego jego cień. Przesuwa się cień chmury.',
      day: 'W południe linie są prawie płaskie. Pod wieczór słońce stoi nisko i każdy grzbiet rzuca cień. Po zmroku poza obrazem świeci kamienna latarnia.',
      how: [
        'Blisko kamieni linie idą za ich kształtem, a dalej biegną wzdłuż ogrodu, tak jak prowadziłyby je prawdziwe grabie.',
        'Żwir, kamienie i cienie rysują się raz na minutę. Klatka dodaje cztery liście, więc ta scena prawie nic nie kosztuje.',
      ],
    },
  },
  viaduct: {
    hour: 19.5,
    night: 22,
    moods: ['nature', 'city'],
    colours: { highland: 'blue', 'autumn-line': 'warm', 'jade-gorge': 'green' },
    en: {
      title: 'Viaduct: train and misty valley live wallpaper',
      description:
        'A train crosses a stone viaduct over a valley full of mist, with lit windows at night. Free animated wallpaper for Windows, macOS and Linux.',
      summary: 'A train crossing a stone viaduct high above a valley full of mist.',
      alt: 'A stone railway viaduct above mist and fir trees at sunset, with a train on it',
      motion: 'The mist moves behind the bridge and in front of its piers. A train comes every three minutes or so, from one side or the other.',
      day: 'The light on the stone follows the sun, and the valley turns pink at sunset. After dark the windows of the train light the parapet as it passes.',
      how: [
        'Ridges, firs, arches and every course of stone are drawn once a minute, with a number that says what stands where.',
        'That number lets the mist flow between the layers: behind the bridge, then in front of its feet, and never over the firs that stand near you.',
      ],
    },
    pl: {
      title: 'Viaduct: tapeta z pociągiem i mglistą doliną',
      description:
        'Pociąg jedzie kamiennym wiaduktem nad doliną pełną mgły, a w nocy świecą jego okna. Darmowa animowana tapeta na Windows, macOS i Linux.',
      summary: 'Pociąg na kamiennym wiadukcie wysoko nad doliną pełną mgły.',
      alt: 'Kamienny wiadukt kolejowy nad mgłą i jodłami o zachodzie słońca, z jadącym pociągiem',
      motion: 'Mgła płynie za mostem i przed jego filarami. Pociąg jedzie mniej więcej co trzy minuty, raz z jednej, raz z drugiej strony.',
      day: 'Światło na kamieniu idzie za słońcem, a o zachodzie dolina różowieje. Po zmroku okna pociągu oświetlają mijaną barierę.',
      how: [
        'Grzbiety, jodły, łuki i każda warstwa kamienia rysują się raz na minutę razem z liczbą, która mówi, co gdzie stoi.',
        'Dzięki tej liczbie mgła płynie między warstwami: za mostem, potem przed jego filarami, ale nigdy przed jodłami, które rosną blisko.',
      ],
    },
  },
  balloons: {
    hour: 7.6,
    night: 20.6,
    moods: ['sky', 'nature'],
    colours: { festival: 'red', linen: 'warm', lagoon: 'green' },
    en: {
      title: 'Balloons: animated hot-air balloon wallpaper',
      description:
        'Hot-air balloons drift over soft hills and glow from inside after dark. Free animated live wallpaper for Windows, macOS and Linux.',
      summary: 'Hot-air balloons drifting over hills, lit from inside after dark.',
      alt: 'Red and yellow hot-air balloons over misty green hills under a morning sky',
      motion: 'The balloons drift with one wind, rise and sink a little, and turn slowly. Mist moves between the hills.',
      day: 'In the morning the hills are pale with mist. At sunset the cloth takes the colour of the sky, and after dark each burner lights its balloon from inside, one after another.',
      how: [
        'Each balloon is one round shape. Its sewn panels are only lines of longitude, so they come round the side as it turns.',
        'The hills, fields and trees are drawn once a minute. A frame adds the balloons, the clouds and the mist.',
      ],
    },
    pl: {
      title: 'Balloons: animowana tapeta z balonami',
      description:
        'Balony na ogrzane powietrze płyną nad łagodnymi wzgórzami, a po zmroku świecą od środka. Darmowa animowana tapeta na Windows, macOS i Linux.',
      summary: 'Balony płynące nad wzgórzami, po zmroku oświetlone od środka.',
      alt: 'Czerwono-żółte balony nad zamglonymi zielonymi wzgórzami pod porannym niebem',
      motion: 'Balony płyną z jednym wiatrem, lekko się wznoszą i opadają, i powoli się obracają. Między wzgórzami przesuwa się mgła.',
      day: 'Rano wzgórza bledną we mgle. O zachodzie tkanina nabiera koloru nieba, a po zmroku palniki po kolei oświetlają balony od środka.',
      how: [
        'Każdy balon to jeden okrągły kształt. Jego zszyte pasy to po prostu południki, więc przy obrocie wychodzą zza krawędzi.',
        'Wzgórza, pola i drzewa rysują się raz na minutę. Klatka dodaje balony, chmury i mgłę.',
      ],
    },
  },
  terraces: {
    hour: 17.6,
    night: 22,
    moods: ['nature', 'water'],
    colours: { 'first-water': 'green', copper: 'warm', jade: 'green' },
    en: {
      title: 'Terraces: rice field wallpaper that moves',
      description:
        'Flooded rice terraces from above, each field a mirror for the clouds and the low sun. Free animated wallpaper for Windows, macOS and Linux.',
      summary: 'Flooded rice fields on a hillside, each one a mirror for the sky.',
      alt: 'Curved rice terraces seen from above, with the sky in the water and groups of trees',
      motion: 'Clouds cross the water from field to field, a wind makes it rough here and there, and thin mist passes over the hill.',
      day: 'The water shows the sky of the hour: pale at noon, orange and violet at sunset, dark blue with a trace of the moon at night.',
      how: [
        'The fields are the height of one hill cut into steps, so every bank follows the slope as it does in real terraces.',
        'Each field shows a slightly different part of the sky. That small jump at the banks is what makes it look like water.',
      ],
    },
    pl: {
      title: 'Terraces: animowana tapeta z polami ryżowymi',
      description:
        'Zalane tarasy ryżowe z góry, każde pole to lustro dla chmur i niskiego słońca. Darmowa animowana tapeta na Windows, macOS i Linux.',
      summary: 'Zalane pola ryżowe na zboczu, każde jest lustrem nieba.',
      alt: 'Kręte tarasy ryżowe widziane z góry, z niebem w wodzie i kępami drzew',
      motion: 'Chmury przechodzą po wodzie z pola na pole, wiatr miejscami ją marszczy, a nad zboczem płynie cienka mgła.',
      day: 'Woda pokazuje niebo o danej godzinie: blade w południe, pomarańczowe i fioletowe o zachodzie, granatowe ze śladem księżyca w nocy.',
      how: [
        'Pola to wysokość jednego wzgórza pocięta na stopnie, więc każda grobla idzie za zboczem, jak na prawdziwych tarasach.',
        'Każde pole pokazuje trochę inny kawałek nieba. To ten mały przeskok na groblach sprawia, że wygląda to jak woda.',
      ],
    },
  },
  leadlight: {
    hour: 16.5,
    night: 22.5,
    moods: ['abstract'],
    colours: { chapel: 'blue', rosewood: 'red', orchard: 'green' },
    en: {
      title: 'Leadlight: stained glass window live wallpaper',
      description:
        'A stained glass sunrise lit from behind by the sun of the hour, with clouds passing outside. Free live wallpaper for Windows, macOS and Linux.',
      summary: 'A stained glass window that is lit by the sun of the hour.',
      alt: 'A stained glass window with a rising sun, blue and cream rays and green water',
      motion: 'Clouds and the shade of a branch pass outside, so pieces of glass brighten and fade one after another.',
      day: 'The bright place behind the glass moves from one side to the other with the sun. At night only the moon is left, and the colours turn deep and dark.',
      how: [
        'Rings, rays and waves cut the pane into pieces. Every piece gets its own thickness and its own grain.',
        'The glass and the lead are drawn once a minute. A frame only changes the light behind them.',
      ],
    },
    pl: {
      title: 'Leadlight: animowana tapeta z witrażem',
      description:
        'Witraż ze wschodem słońca, podświetlony słońcem o danej godzinie, za którym płyną chmury. Darmowa tapeta na Windows, macOS i Linux.',
      summary: 'Witraż podświetlony słońcem o danej godzinie.',
      alt: 'Witraż ze wschodzącym słońcem, niebieskimi i kremowymi promieniami oraz zieloną wodą',
      motion: 'Za oknem przechodzą chmury i cień gałęzi, więc szkiełka po kolei jaśnieją i gasną.',
      day: 'Jasne miejsce za szkłem wędruje ze słońcem z jednej strony na drugą. W nocy zostaje tylko księżyc, a kolory robią się głębokie i ciemne.',
      how: [
        'Kręgi, promienie i fale tną szybę na kawałki. Każdy ma swoją grubość i swój rysunek szkła.',
        'Szkło i ołów rysują się raz na minutę. Klatka zmienia tylko światło za nimi.',
      ],
    },
  },
  gearwork: {
    hour: 11,
    night: 21.5,
    moods: ['abstract'],
    colours: { brass: 'warm', 'rose-gold': 'warm', blued: 'blue' },
    en: {
      title: 'Gearwork: watch movement live wallpaper',
      description:
        'Brass wheels of a watch that mesh and turn at the speed of a real movement. Free animated wallpaper for Windows, macOS and Linux.',
      summary: 'The wheels of a watch, turning at the speed of a real one.',
      alt: 'Large brass gear wheels with ruby bearings over a striped steel plate',
      motion: 'The fourth wheel turns once in a minute and the centre wheel once in an hour. The small steel wheel is the only one that is quick.',
      day: 'The light runs over the brushed metal with the sun. In the evening the brass turns to copper, and at night only the edges shine.',
      how: [
        'The wheels have 80, 75 and 80 teeth and drive pinions of 10, 10 and 8, so the times are true and all teeth meet.',
        'Only the plate is drawn once a minute. The wheels are computed for each frame, because every tooth moves.',
      ],
    },
    pl: {
      title: 'Gearwork: tapeta z mechanizmem zegarka',
      description:
        'Mosiężne koła zegarka, które zazębiają się i obracają w tempie prawdziwego mechanizmu. Darmowa tapeta na Windows, macOS i Linux.',
      summary: 'Koła zegarka obracające się w tempie prawdziwego mechanizmu.',
      alt: 'Duże mosiężne koła zębate z rubinowymi łożyskami nad stalową płytą w pasy',
      motion: 'Koło sekundowe obraca się raz na minutę, a koło środkowe raz na godzinę. Szybkie jest tylko małe stalowe kółko.',
      day: 'Światło przesuwa się po szczotkowanym metalu razem ze słońcem. Wieczorem mosiądz robi się miedziany, a w nocy lśnią tylko krawędzie.',
      how: [
        'Koła mają 80, 75 i 80 zębów i napędzają zębniki po 10, 10 i 8, więc czasy się zgadzają, a wszystkie zęby trafiają na siebie.',
        'Raz na minutę rysuje się tylko płyta. Koła liczone są w każdej klatce, bo rusza się każdy ząb.',
      ],
    },
  },
  blossom: {
    hour: 18.4,
    night: 22.5,
    moods: ['nature', 'minimal'],
    colours: { yoshino: 'red', apricot: 'warm', 'white-plum': 'green' },
    en: {
      title: 'Blossom: cherry blossom wallpaper that moves',
      description:
        'A cherry branch sways in a light wind and lets a petal go now and then. Free animated spring wallpaper for Windows, macOS and Linux.',
      summary: 'A cherry branch in the wind, letting go of a petal now and then.',
      alt: 'A branch full of pale pink cherry flowers before a soft blue and pink sky',
      motion: 'The branch bends a little, most at its thin end. Petals come loose one at a time and turn as they fall.',
      day: 'White and pink at noon, warm at sunset. At night the flowers are pale blue and the moon stands behind the branch.',
      how: [
        'The wood is thirteen short pieces, and flowers grow only where a piece is near. Each flower has five notched petals.',
        'The branch is drawn once a minute. A frame moves the finished picture by a few pixels, as the wind would, and adds the petals.',
      ],
    },
    pl: {
      title: 'Blossom: animowana tapeta z kwiatem wiśni',
      description:
        'Gałąź wiśni kołysze się na lekkim wietrze i co jakiś czas gubi płatek. Darmowa animowana tapeta na wiosnę na Windows, macOS i Linux.',
      summary: 'Gałąź wiśni na wietrze, która co jakiś czas gubi płatek.',
      alt: 'Gałąź pełna bladoróżowych kwiatów wiśni na tle miękkiego, niebiesko-różowego nieba',
      motion: 'Gałąź lekko się ugina, najmocniej na cienkim końcu. Płatki odrywają się pojedynczo i obracają się, gdy spadają.',
      day: 'W południe biel i róż, o zachodzie ciepłe światło. W nocy kwiaty są bladoniebieskie, a za gałęzią stoi księżyc.',
      how: [
        'Drewno to trzynaście krótkich odcinków, a kwiaty rosną tylko tam, gdzie któryś jest blisko. Każdy ma pięć wciętych płatków.',
        'Gałąź rysuje się raz na minutę. Klatka przesuwa gotowy obraz o kilka pikseli, jak zrobiłby to wiatr, i dodaje płatki.',
      ],
    },
  },
}

/* The first ones, for a varied start. Every other wallpaper follows in the order of this file. */
const first = ['dunes', 'riverside', 'balloons', 'kelp', 'leadlight', 'windowlight', 'cloudsea', 'papercut', 'blossom', 'viaduct', 'terraces', 'aurora', 'gearwork', 'mobile', 'lanterns', 'fluted', 'pond', 'hearth', 'downtown', 'tideline', 'raked', 'orrery', 'pleat', 'beacon']

export const order = [...first, ...Object.keys(wallpapers).filter((id) => !first.includes(id))]
export const name = (id) => id[0].toUpperCase() + id.slice(1)
