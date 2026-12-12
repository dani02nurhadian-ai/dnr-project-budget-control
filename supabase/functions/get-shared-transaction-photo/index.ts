import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const bucket = "dnr-tx-photo-ciphertext";
const corsHeaders = {
  "Access-Control-Allow-Origin": "https://budgetingdnr.netlify.app",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Cache-Control": "no-store",
};

function respond(body: Record<string, unknown>, status: number) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

Deno.serve(async (request) => {
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }
  if (request.method !== "POST") {
    return respond({ error: "Method not allowed." }, 405);
  }

  let body: { token?: unknown; transactionId?: unknown };
  try {
    body = await request.json();
  } catch {
    return respond({ error: "Invalid request body." }, 400);
  }

  const token = typeof body.token === "string" ? body.token : "";
  const transactionId = typeof body.transactionId === "string" ? body.transactionId : "";
  if (token.length < 32 || !/^[0-9a-f-]{36}$/i.test(transactionId)) {
    return respond({ error: "Invalid share or transaction." }, 400);
  }

  const supabaseUrl = Deno.env.get("SUPABASE_URL");
  const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!supabaseUrl || !serviceRoleKey) {
    console.error("Required Supabase function environment is missing.");
    return respond({ error: "Photo access is temporarily unavailable." }, 500);
  }

  try {
    const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(token));
    const tokenHash = Array.from(new Uint8Array(digest), (byte) =>
      byte.toString(16).padStart(2, "0")
    ).join("");
    const admin = createClient(supabaseUrl, serviceRoleKey, {
      auth: { autoRefreshToken: false, persistSession: false },
    });

    const { data: share, error: shareError } = await admin
      .from("project_shares")
      .select("project_id, can_view_photos")
      .eq("token_hash", tokenHash)
      .eq("active", true)
      .maybeSingle();
    if (shareError) {
      console.error("Share lookup failed:", shareError.message);
      return respond({ error: "Photo access could not be verified." }, 500);
    }
    if (!share || !share.can_view_photos) {
      return respond({ error: "This link does not have photo access." }, 403);
    }

    const { data: transaction, error: transactionError } = await admin
      .from("transactions")
      .select("photo_path, photo_mime")
      .eq("id", transactionId)
      .eq("project_id", share.project_id)
      .maybeSingle();
    if (transactionError) {
      console.error("Transaction photo lookup failed:", transactionError.message);
      return respond({ error: "Photo access could not be verified." }, 500);
    }
    if (!transaction?.photo_path) {
      return respond({ error: "No photo is attached to this transaction." }, 404);
    }

    const { data: signed, error: signingError } = await admin.storage
      .from(bucket)
      .createSignedUrl(transaction.photo_path, 60);
    if (signingError || !signed?.signedUrl) {
      console.error("Photo URL signing failed:", signingError?.message ?? "No URL returned.");
      return respond({ error: "The photo could not be opened." }, 500);
    }

    return respond(
      { signedUrl: signed.signedUrl, photoMime: transaction.photo_mime },
      200,
    );
  } catch (error) {
    console.error("Photo signing request failed:", error);
    return respond({ error: "The photo could not be opened." }, 500);
  }
});
