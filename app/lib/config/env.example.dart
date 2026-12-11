// TEMPLATE — copy this file to `env.dart` in the same folder and fill it in.
// `env.dart` is in .gitignore, so your values never reach GitHub.
//
// For local development, run `supabase status` in the project folder and copy:
//   API_URL          -> supabaseUrl
//   PUBLISHABLE_KEY  -> supabasePublishableKey
//
// Only the publishable (anon) key belongs here. Never put the secret or
// service-role key in the app.
class Env {
  static const supabaseUrl = 'http://127.0.0.1:54321';
  static const supabasePublishableKey = 'PASTE_PUBLISHABLE_KEY_HERE';
}
