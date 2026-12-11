// Public QR image for a KeyCircle invite. Returns a PNG that encodes the join link for one token.
// No database access: the token is only placed in the URL, so this reveals nothing beyond the link itself.
// Deployed to Supabase project "keycircle" with verify_jwt = false.
import QRCode from "npm:qrcode@1.5.4";

const JOIN = "https://buildfromideas.ai/keycircle/join?t=";
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

Deno.serve(async (req: Request) => {
  const t = new URL(req.url).searchParams.get("t") ?? "";
  if (!UUID.test(t)) return new Response("Not found", { status: 404 });
  const png: Uint8Array = await QRCode.toBuffer(JOIN + t.toLowerCase(), {
    type: "png", width: 480, margin: 2, errorCorrectionLevel: "M",
    color: { dark: "#1B2350", light: "#FFFFFF" },
  });
  return new Response(png, {
    headers: { "Content-Type": "image/png", "Cache-Control": "public, max-age=31536000, immutable", "Access-Control-Allow-Origin": "*" },
  });
});
