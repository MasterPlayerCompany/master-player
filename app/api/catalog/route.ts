import { NextRequest, NextResponse } from "next/server";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const actions: Record<string, string> = {
  live: "get_live_streams",
  movies: "get_vod_streams",
  series: "get_series",
};

export async function GET(request: NextRequest) {
  const type = request.nextUrl.searchParams.get("type") ?? "live";
  const action = actions[type];
  if (!action) return NextResponse.json({ error: "Categoría no válida." }, { status: 400 });

  const base = process.env.XTREAM_BASE_URL?.replace(/\/+$/, "");
  const username = process.env.XTREAM_USERNAME;
  const password = process.env.XTREAM_PASSWORD;
  if (!base || !username || !password) {
    return NextResponse.json({ error: "El servidor todavía no está configurado en el backend." }, { status: 503 });
  }

  try {
    const url = new URL("/player_api.php", base);
    url.search = new URLSearchParams({ username, password, action }).toString();
    const upstream = await fetch(url, { cache: "no-store", signal: AbortSignal.timeout(30000) });
    if (!upstream.ok) return NextResponse.json({ error: `El proveedor respondió HTTP ${upstream.status}.` }, { status: 502 });
    const data: unknown = await upstream.json();
    if (!Array.isArray(data)) return NextResponse.json({ error: "El proveedor devolvió un catálogo no válido." }, { status: 502 });

    const safeItems = data.map((raw: Record<string, unknown>) => ({
      name: String(raw.name ?? "Sin título"),
      stream_id: String(raw.stream_id ?? raw.series_id ?? ""),
      stream_icon: String(raw.stream_icon ?? raw.cover ?? ""),
      container_extension: String(raw.container_extension ?? ""),
    })).filter((item: { stream_id: string }) => item.stream_id.length > 0);

    return NextResponse.json({ items: safeItems }, { headers: { "Cache-Control": "no-store" } });
  } catch {
    return NextResponse.json({ error: "No se pudo conectar con el proveedor. Inténtalo de nuevo." }, { status: 502 });
  }
}
