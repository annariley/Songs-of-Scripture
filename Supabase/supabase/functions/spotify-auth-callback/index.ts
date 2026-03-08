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

    // Step 1: Exchange authorization code for Spotify tokens
    // Confidential client: include both client_secret and code_verifier
    const tokenResponse = await fetch("https://accounts.spotify.com/api/token", {
      method: "POST",
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
        "Authorization": "Basic " + btoa(SPOTIFY_CLIENT_ID + ":" + SPOTIFY_CLIENT_SECRET),
      },
      body: new URLSearchParams({
        grant_type: "authorization_code",
        code,
        redirect_uri: SPOTIFY_REDIRECT_URI,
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
      const profileError = await profileResponse.text();
      return new Response(
        JSON.stringify({
          error: "Failed to fetch Spotify profile",
          status: profileResponse.status,
          details: profileError,
        }),
        { status: 500, headers: { "Content-Type": "application/json" } }
      );
    }

    const profile = await profileResponse.json();
    const userEmail = profile.email || `${profile.id}@spotify.songsofscripture.app`;

    // Step 3: Create Supabase admin client
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);

    // Step 4: Create or get auth user with a stable password derived from Spotify ID
    const stablePassword = `spotify_${profile.id}_${SPOTIFY_CLIENT_SECRET.slice(0, 8)}`;

    // Try to sign in first (existing user)
    let session;
    const { data: signInData, error: signInError } =
      await supabase.auth.signInWithPassword({
        email: userEmail,
        password: stablePassword,
      });

    if (signInData?.session) {
      session = signInData.session;

      // Update profile
      await supabase
        .from("users")
        .update({
          display_name: profile.display_name,
          avatar_url: profile.images?.[0]?.url,
          updated_at: new Date().toISOString(),
        })
        .eq("spotify_user_id", profile.id);
    } else {
      // Sign-in failed — either user doesn't exist or password doesn't match (old user without password)

      // First, try to find existing user by email via admin API
      const { data: existingUsers } = await supabase.auth.admin.listUsers();
      const existingUser = existingUsers?.users?.find((u: any) => u.email === userEmail);

      if (existingUser) {
        // User exists but was created without our password — update their password
        await supabase.auth.admin.updateUserById(existingUser.id, {
          password: stablePassword,
          email_confirm: true,
          user_metadata: {
            spotify_user_id: profile.id,
            display_name: profile.display_name,
          },
        });

        // Ensure app profile row exists
        await supabase.from("users").upsert({
          id: existingUser.id,
          spotify_user_id: profile.id,
          display_name: profile.display_name,
          avatar_url: profile.images?.[0]?.url,
          updated_at: new Date().toISOString(),
        }, { onConflict: "id" });
      } else {
        // Truly new user — create via admin API
        const { data: newUser, error: createError } =
          await supabase.auth.admin.createUser({
            email: userEmail,
            password: stablePassword,
            email_confirm: true,
            user_metadata: {
              spotify_user_id: profile.id,
              display_name: profile.display_name,
            },
          });

        if (createError || !newUser.user) {
          return new Response(
            JSON.stringify({ error: "Failed to create user", details: createError?.message }),
            { status: 500, headers: { "Content-Type": "application/json" } }
          );
        }

        // Create app profile row
        await supabase.from("users").insert({
          id: newUser.user.id,
          spotify_user_id: profile.id,
          display_name: profile.display_name,
          avatar_url: profile.images?.[0]?.url,
        });
      }

      // Now sign in with the (newly set) password
      const { data: newSession, error: newSignInError } =
        await supabase.auth.signInWithPassword({
          email: userEmail,
          password: stablePassword,
        });

      if (newSignInError || !newSession.session) {
        return new Response(
          JSON.stringify({ error: "Failed to create session", details: newSignInError?.message }),
          { status: 500, headers: { "Content-Type": "application/json" } }
        );
      }

      session = newSession.session;
    }

    // Step 5: Store Spotify refresh token server-side
    await supabase
      .from("user_spotify_tokens")
      .upsert({
        user_id: session.user.id,
        refresh_token: tokens.refresh_token,
        updated_at: new Date().toISOString(),
      }, { onConflict: "user_id" });

    // Step 6: Return real Supabase JWT + Spotify access token
    return new Response(
      JSON.stringify({
        supabase_access_token: session.access_token,
        supabase_refresh_token: session.refresh_token,
        spotify_access_token: tokens.access_token,
        spotify_expires_in: tokens.expires_in,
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
