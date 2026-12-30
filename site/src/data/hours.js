/*
 * The hours that have a still, close together where the light changes fast, and
 * the two shapes of them. The page shows the nearest one until the scene moves.
 */
export const hours = [0, 4.5, 5, 5.5, 6, 6.5, 7, 7.5, 8, 9, 10.5, 12, 14, 16, 17.5, 18.5, 19, 19.5, 20, 20.5, 21, 21.5, 22.5]
export const shapes = { wide: 16 / 9, tall: 3 / 4 }
export const sizes = { wide: [1600, 900], tall: [900, 1200] }
export const hourPicture = (id, hour, shape) => `/stills/hours/${id}-at-${String(hour).replace('.', '-')}-${shape}.webp`
