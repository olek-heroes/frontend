import type { NextConfig } from "next";
import { resolve } from "node:path";

export default {
    output: "standalone",
    devIndicators: false,
    reactCompiler: true,
    trailingSlash: true,
    turbopack: { 
        root: resolve(__dirname, "..") 
    },
} satisfies NextConfig
