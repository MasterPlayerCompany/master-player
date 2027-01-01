import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "Master Player | Tu entretenimiento, en un solo lugar",
  description: "Master Player reúne películas, series y televisión en vivo en una experiencia sencilla.",
};

export default function RootLayout({
  children,
}: Readonly<{ children: React.ReactNode }>) {
  return (
    <html lang="es">
      <body>{children}</body>
    </html>
  );
}
