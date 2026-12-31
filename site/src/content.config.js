/* Where the guides are and what their headers hold. */
import { defineCollection } from 'astro:content'
import { z } from 'astro/zod'
import { glob } from 'astro/loaders'

const guides = defineCollection({
  loader: glob({ base: './src/content', pattern: '{en,pl}/*.md' }),
  schema: z.object({
    title: z.string().max(60),
    description: z.string().min(100).max(155),
    heading: z.string(),
  }),
})

export const collections = { guides }
