import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const SPOTIFY_CLIENT_ID = Deno.env.get("SPOTIFY_CLIENT_ID")!;
const SPOTIFY_CLIENT_SECRET = Deno.env.get("SPOTIFY_CLIENT_SECRET")!;
const SPOTIFY_REDIRECT_URI = Deno.env.get("SPOTIFY_REDIRECT_URI")!;
const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;

serve(async (req) => {
  try {
    const { code, code_verifier } = await req.json();

    if (!code || !code_verifier) {
      return new Response(
        JSON.stringify({ error: "Missing code or code_verifier" }),
        { status: 400, headers: { "Content-Type": "application/json" } }
      );
    }

    // Step 1: Exchange authorization code for tokens
    const tokenResponse = await fetch("https://accounts.spotify.com/api/token", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        grant_type: "authorization_code",
        code,
        redirect_uri: SPOTIFY_REDIRECT_URI,
        client_id: SPOTIFY_CLIENT_ID,
        client_secret: SPOTIFY_CLIENT_SECRET,
        code_verifier,
      }),
    });

    if (!tokenResponse.ok) {
      const error = await tokenResponse.text();
      return new Response(
        JSON.stringify({ error: "Token exchange failed", details: error }),
        { status: 401, headers: { "Content-Type": "application/json" } }
      );
    }

    const tokens = await tokenResponse.json();

    // Step 2: Get Spotify user profile
    const profileResponse = await fetch("https://api.spotify.com/v1/me", {
      headers: { Authorization: `Bearer ${tokens.access_token}` },
    });

    if (!profileResponse.ok) {
      return new Response(
        JSON.stringify({ error: "Failed to fetch Spotify profile" }),
        { status: 500, headers: { "Content-Type": "application/json" } }
      );
    }

    const profile = await profileResponse.json();

    // Step 3: Create or update Supabase user
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);

    // Check if user exists
    const { data: existingUsers } = await supabase
      .from("users")
      .select("id")
      .eq("spotify_user_id", profile.id)
      .limit(1);

    let userId: string;

    if (existingUsers && existingUsers.length > 0) {
      userId = existingUsers[0].id;

      // Update user profile
      await supabase
        .from("users")
        .update({
          display_name: profile.display_name,
          avatar_url: profile.images?.[0]?.url,
          updated_at: new Date().toISOString(),
        })
        .eq("id", userId);
    } else {
      // Create auth user
      const { data: authUser, error: authError } =
        await supabase.auth.admin.createUser({
          email: profile.email || `${profile.id}@spotify.placeholder`,
          email_confirm: true,
          user_metadata: {
            spotify_user_id: profile.id,
            display_name: profile.display_name,
          },
        });

      if (authError || !authUser.user) {
        return new Response(
          JSON.stringify({ error: "Failed to create user", details: authError?.message }),
          { status: 500, headers: { "Content-Type": "application/json" } }
        );
      }

      userId = authUser.user.id;

      // Create app user profile
      await supabase.from("users").insert({
        id: userId,
        spotify_user_id: profile.id,
        display_name: profile.display_name,
        avatar_url: profile.images?.[0]?.url,
      });
    }

    // Step 4: Store refresh token securely (server-side only)
    await supabase
      .from("user_spotify_tokens")
      .upsert({
        user_id: userId,
        refresh_token: tokens.refresh_token,
        updated_at: new Date().toISOString(),
      }, { onConflict: "user_id" });

    // Step 5: Generate Supabase session for the user
    const { data: session, error: sessionError } =
      await supabase.auth.admin.generateLink({
        type: "magiclink",
        email: profile.email || `${profile.id}@spotify.placeholder`,
      });

    // For simplicity, we'll create a custom JWT-like approach
    // In production, you'd use generateLink or a custom JWT
    const { data: tokenData } = await supabase.auth.admin.generateLink({
      type: "magiclink",
      email: profile.email || `${profile.id}@spotify.placeholder`,
    });

    return new Response(
      JSON.stringify({
        supabase_access_token: tokenData?.properties?.hashed_token || userId,
        supabase_refresh_token: userId,
        spotify_access_token: tokens.access_token,
        spotify_expires_in: tokens.expires_in,
        user_id: userId,
      }),
      { status: 200, headers: { "Content-Type": "application/json" } }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({ error: "Internal server error", details: String(error) }),
      { status: 500, headers: { "Content-Type": "application/json" } }
    );
  }
});
