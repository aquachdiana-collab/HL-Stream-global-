import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "HL STREAM — Connect. Create. Stream. Share.",
  description: "A global place to connect, create, stream and share."
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
