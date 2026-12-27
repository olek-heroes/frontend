import { ThemeProvider } from "@wrksz/themes/next"
import type { Metadata, Viewport } from "next"
import type { IChildren } from "../libs/models/common/components/interfaces/IChildren"
import type { JSX } from "react"
import "@/enershift/styles/common/BaseStyles.css"

const metadata: Metadata = {}
const viewport: Viewport = {}

function RootLayout({ children }: Readonly<IChildren>): JSX.Element {
    return (
        <html lang="en" className="h-full antialiased" suppressHydrationWarning>
            <body className="min-h-full flex flex-col">
                <ThemeProvider attribute="class" defaultTheme="system" enableSystem>
                    {children}
                </ThemeProvider>
            </body>
        </html>
    )
}

export { metadata, viewport }
export default RootLayout
