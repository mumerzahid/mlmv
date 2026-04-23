
// @Assert(FILES_API_ORIGIN.length != 0, "FILES_API_ORIGIN is empty")
const FILES_API_ORIGIN = String.fromEnvironment("FILES_API_ORIGIN");

// @Assert(FILES_S3_ORIGIN.length != 0, "FILES_S3_ORIGIN is empty")
const FILES_S3_ORIGIN = String.fromEnvironment("FILES_S3_ORIGIN");

// @Assert(
//   ACCOUNT_MGMT_API_ORIGIN.length != 0,
//   "ACCOUNT_MGMT_API_ORIGIN is empty",
// )
const ACCOUNT_MGMT_API_ORIGIN =
    String.fromEnvironment("ACCOUNT_MGMT_API_ORIGIN");

// @Assert(STREAM_CHAT_API_KEY.length != 0, "STREAM_CHAT_API_KEY is empty")
const String STREAM_CHAT_API_KEY =
    String.fromEnvironment("STREAM_CHAT_API_KEY");

// @Assert(HASURA_URL.length != 0, "HASURA_URL is empty")
const String HASURA_URL = String.fromEnvironment("HASURA_URL");

// @Assert(AUTH0_CLIENT_ID.length != 0, "AUTH0_CLIENT_ID is empty")
const String AUTH0_CLIENT_ID = String.fromEnvironment("AUTH0_CLIENT_ID");

// @Assert(AUTH0_ORIGIN.length != 0, "AUTH0_ORIGIN is empty")
const String AUTH0_ORIGIN = String.fromEnvironment("AUTH0_ORIGIN");

// @Assert(SUPABASE_URL.length != 0, "SUPABASE_URL is empty")
const String SUPABASE_URL = String.fromEnvironment("SUPABASE_URL");

// @Assert(SUPABASE_ANON_KEY.length != 0, "SUPABASE_ANON_KEY is empty")
const String SUPABASE_ANON_KEY = String.fromEnvironment("SUPABASE_ANON_KEY");

const String GEMINI_API_KEY = String.fromEnvironment("GEMINI_API_KEY");

const DEBUG_RIVERPOD_LOGGER = bool.hasEnvironment("DEBUG_RIVERPOD_LOGGER");
const DEBUG_ACCESSIBILITY = bool.hasEnvironment("DEBUG_ACCESSIBILITY");
const DEBUG_SEMANTICS = bool.hasEnvironment("DEBUG_SEMANTICS");
 
const String TWILIO_SID = String.fromEnvironment("TWILIO_SID");
const String TWILIO_AUTH_TOKEN = String.fromEnvironment("TWILIO_AUTH_TOKEN");
const String TWILIO_FROM_NUMBER = String.fromEnvironment("TWILIO_FROM_NUMBER");
const String SENDGRID_API_KEY = String.fromEnvironment("SENDGRID_API_KEY");
const String SENDGRID_FROM_EMAIL = String.fromEnvironment("SENDGRID_FROM_EMAIL");
const String SUPABASE_SERVICE_ROLE_KEY = String.fromEnvironment("SUPABASE_SERVICE_ROLE_KEY");
