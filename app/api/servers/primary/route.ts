import { NextResponse } from "next/server";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  const base = process.env.XTREAM_BASE_URL?.replace(/\/+$/, "");
  const username = process.env.XTREAM_USERNAME;
  const password = process.env.XTREAM_PASSWORD;
  if (!base || !username || !password) {
    return NextResponse.json({ error: "El servidor todavía no está configurado." }, { status: 503 });
  }

  try {
    const url = new URL("/player_api.php", base);
    url.search = new URLSearchParams({ username, password }).toString();
    const response = await fetch(url, { cache: "no-store", signal: AbortSignal.timeout(20000) });
    if (!response.ok) return NextResponse.json({ error: `El proveedor respondió HTTP ${response.status}.` }, { status: 502 });
    const data = await response.json();
    if (data?.user_info?.auth !== 1 && data?.user_info?.auth !== "1") {
      return NextResponse.json({ error: "El proveedor rechazó la conexión." }, { status: 502 });
    }
    return NextResponse.json({ connected: true }, { headers: { "Cache-Control": "no-store" } });
  } catch {
    return NextResponse.json({ error: "No se pudo establecer conexión con el servidor." }, { status: 502 });
  }
}
