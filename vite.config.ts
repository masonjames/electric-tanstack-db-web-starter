import { defineConfig } from "vite"
import { devtools } from "@tanstack/devtools-vite"
import { tanstackStart } from "@tanstack/react-start/plugin/vite"
import viteReact from "@vitejs/plugin-react"
import viteTsConfigPaths from "vite-tsconfig-paths"
import tailwindcss from "@tailwindcss/vite"
import { nitro } from "nitro/vite"
import { caddyPlugin } from "./src/vite-plugin-caddy"

// For production Docker/Dokploy builds, use Nitro's default Node server preset.
// Set NITRO_PRESET explicitly only for non-Docker targets such as aws-lambda/SST.
const nitroPreset = process.env.NITRO_PRESET || undefined

const config = defineConfig(({ command }) => ({
  plugins: [
    devtools(),
    nitro({
      preset: nitroPreset,
      awsLambda: {
        streaming: true,
      },
    }),
    viteTsConfigPaths({
      projects: [`./tsconfig.json`],
    }),
    ...(command === `serve` ? [caddyPlugin()] : []),
    tailwindcss(),
    tanstackStart(),
    viteReact(),
  ],
  optimizeDeps: {
    exclude: [`@tanstack/start-server-core`],
  },
  ssr: {
    noExternal: [`zod`, `drizzle-orm`],
  },
}))

export default config
