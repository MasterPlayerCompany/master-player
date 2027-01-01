import { NextResponse } from "next/server";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

export async function GET() {
  return NextResponse.json({
    servers: [{ id: "primary", name: "Servidor principal", description: "Catálogo de entretenimiento" }],
  }, { headers: { "Cache-Control": "no-store" } });
}
