import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.43.4";
import { create, getNumericDate, Header } from "https://deno.land/x/djwt@v2.9.1/mod.ts";

// Funktion för att hämta en Google Auth Token
async function getGoogleAuthToken(serviceAccount: any) {
  const header: Header = {
    alg: "RS256",
    typ: "JWT",
  };

  const now = Math.floor(Date.now() / 1000);
  const payload = {
    iss: serviceAccount.client_email,
    scope: "https://www.googleapis.com/auth/firebase.messaging",
    aud: "https://oauth2.googleapis.com/token",
    exp: now + 3600, // Token är giltig i 1 timme
    iat: now,
  };

  // ✅ KORRIGERING: Korrekt och robust hantering av den privata nyckeln
  // 1. Rensa bort PEM-formatering och radbrytningar
  const pem = serviceAccount.private_key;
  const pemContents = pem
    .replace('-----BEGIN PRIVATE KEY-----', '')
    .replace('-----END PRIVATE KEY-----', '')
    .replace(/\s/g, ''); // Tar bort all "whitespace"

  // 2. Avkoda från Base64 till ett binärt format som crypto-biblioteket förstår
  const binaryDer = atob(pemContents);
  const buffer = new Uint8Array(binaryDer.length).map((_, i) => binaryDer.charCodeAt(i));

  // 3. Importera den rena, binära nyckeln
  const privateKey = await crypto.subtle.importKey(
    "pkcs8",
    buffer,
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    true,
    ["sign"],
  );

  const jwt = await create(header, payload, privateKey);

  const response = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });

  const data = await response.json();
  if (!response.ok) {
    throw new Error(`Google Auth Error: ${JSON.stringify(data)}`);
  }
  return data.access_token;
}

// Funktion för att skicka notisen via FCM
async function sendFcmNotification(
  serviceAccount: any,
  token: string,
  title: string,
  body: string
) {
  const authToken = await getGoogleAuthToken(serviceAccount);

  const response = await fetch(
    `https://fcm.googleapis.com/v1/projects/${serviceAccount.project_id}/messages:send`,
    {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${authToken}`,
      },
      body: JSON.stringify({
        message: {
          token: token,
          notification: {
            title: title,
            body: body,
          },
          android: {
            priority: "high",
          },
        },
      }),
    }
  );

  if (response.ok) {
    console.log("Push-notis skickad till:", token);
  } else {
    const errorData = await response.json();
    console.error("Fel vid sändning av push-notis:", errorData);
  }
}

// Huvudfunktionen som körs när den anropas av en webhook
serve(async (req) => {
  try {
    const { record } = await req.json();
    const userId = record.user_id;
    const title = record.title;
    const body = record.body;

    if (!userId || !title || !body) {
      throw new Error("Saknar user_id, title, eller body i payload.");
    }

    const supabaseAdminClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? ""
    );

    const { data: profile, error: profileError } = await supabaseAdminClient
      .from("profiles")
      .select("fcm_token")
      .eq("id", userId)
      .single();

    if (profileError) throw new Error(profileError.message);
    if (!profile || !profile.fcm_token) {
      console.log(`Användare ${userId} saknar fcm_token. Avbryter.`);
      return new Response("User has no FCM token", { status: 200 });
    }

    const serviceAccount = JSON.parse(Deno.env.get("FIREBASE_SERVICE_ACCOUNT_KEY")!);
    await sendFcmNotification(serviceAccount, profile.fcm_token, title, body);

    return new Response("OK", { status: 200 });
  } catch (err) {
    console.error("Fel i Edge Function:", err.message);
    return new Response(String(err?.message ?? err), { status: 500 });
  }
});