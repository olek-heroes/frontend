import type { NextConfig } from "next"
import { resolve } from "node:path"

/**
 * @summary Configuration of Next.js.
 * @description Enables standalone output and React Compiler, hides dev indicators, adds trailing slashes to URLs, and sets the Turbopack root.
 * @see {@link https://nextjs.org/docs/app/api-reference/config/next-config-js}
 */
export default {
    output: "standalone",
    devIndicators: false,
    reactCompiler: true,
    trailingSlash: true,
    typedRoutes: true,
    turbopack: {
        root: resolve(__dirname, ".."),
    },
} satisfies NextConfig
