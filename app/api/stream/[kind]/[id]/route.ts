import { NextRequest, NextResponse } from "next/server";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

type Context = { params: Promise<{ kind: string; id: string }> };

export async function GET(request: NextRequest, context: Context) {
  const { kind, id } = await context.params;
  if (!["live", "movie"].includes(kind) || !/^\d+$/.test(id)) {
    return NextResponse.json({ error: "Solicitud de reproducción no válida." }, { status: 400 });
  }

  const base = process.env.XTREAM_BASE_URL?.replace(/\/+$/, "");
  const username = process.env.XTREAM_USERNAME;
  const password = process.env.XTREAM_PASSWORD;
  if (!base || !username || !password) {
    return NextResponse.json({ error: "El servidor todavía no está configurado." }, { status: 503 });
  }

  const requestedExt = request.nextUrl.searchParams.get("ext") ?? (kind === "live" ? "ts" : "mp4");
  const ext = /^[a-zA-Z0-9]{2,5}$/.test(requestedExt) ? requestedExt : (kind === "live" ? "ts" : "mp4");
  const upstreamUrl = new URL(`/${kind}/${encodeURIComponent(username)}/${encodeURIComponent(password)}/${id}.${ext}`, base);
  const headers = new Headers();
  const range = request.headers.get("range");
  if (range) headers.set("Range", range);

  try {
    const upstream = await fetch(upstreamUrl, { headers, cache: "no-store", signal: AbortSignal.timeout(60000) });
    if (!upstream.ok && upstream.status !== 206) {
      return NextResponse.json({ error: "El proveedor no pudo iniciar la reproducción." }, { status: 502 });
    }
    const responseHeaders = new Headers();
    for (const name of ["content-type", "content-length", "content-range", "accept-ranges"]) {
      const value = upstream.headers.get(name);
      if (value) responseHeaders.set(name, value);
    }
    responseHeaders.set("Cache-Control", "no-store");
    return new Response(upstream.body, { status: upstream.status, headers: responseHeaders });
  } catch {
    return NextResponse.json({ error: "Se perdió la conexión con el proveedor." }, { status: 502 });
  }
}
