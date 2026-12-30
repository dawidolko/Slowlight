/* English lives at the root and Polish under /pl/. */
export const everyLanguage = () => [
  { params: { lang: undefined }, props: { lang: 'en' } },
  { params: { lang: 'pl' }, props: { lang: 'pl' } },
]
