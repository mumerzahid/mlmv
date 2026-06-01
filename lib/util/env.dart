import 'package:flutter_dotenv/flutter_dotenv.dart';

// Specific getter variants that use a known literal for compile-time fallback.
String get FILES_API_ORIGIN => dotenv.env['FILES_API_ORIGIN'] ?? const String.fromEnvironment('FILES_API_ORIGIN');
String get FILES_S3_ORIGIN => dotenv.env['FILES_S3_ORIGIN'] ?? const String.fromEnvironment('FILES_S3_ORIGIN');
String get ACCOUNT_MGMT_API_ORIGIN => dotenv.env['ACCOUNT_MGMT_API_ORIGIN'] ?? const String.fromEnvironment('ACCOUNT_MGMT_API_ORIGIN');
String get STREAM_CHAT_API_KEY => dotenv.env['STREAM_CHAT_API_KEY'] ?? const String.fromEnvironment('STREAM_CHAT_API_KEY');
String get HASURA_URL => dotenv.env['HASURA_URL'] ?? const String.fromEnvironment('HASURA_URL');
String get AUTH0_CLIENT_ID => dotenv.env['AUTH0_CLIENT_ID'] ?? const String.fromEnvironment('AUTH0_CLIENT_ID');
String get AUTH0_ORIGIN => dotenv.env['AUTH0_ORIGIN'] ?? const String.fromEnvironment('AUTH0_ORIGIN');
String get SUPABASE_URL => dotenv.env['SUPABASE_URL'] ?? const String.fromEnvironment('SUPABASE_URL');
String get SUPABASE_ANON_KEY => dotenv.env['SUPABASE_ANON_KEY'] ?? const String.fromEnvironment('SUPABASE_ANON_KEY');
String get GEMINI_API_KEY => dotenv.env['GEMINI_API_KEY'] ?? const String.fromEnvironment('GEMINI_API_KEY');

bool get DEBUG_RIVERPOD_LOGGER => (dotenv.env['DEBUG_RIVERPOD_LOGGER']?.toLowerCase() == 'true') || const bool.fromEnvironment('DEBUG_RIVERPOD_LOGGER', defaultValue: false);
bool get DEBUG_ACCESSIBILITY => (dotenv.env['DEBUG_ACCESSIBILITY']?.toLowerCase() == 'true') || const bool.fromEnvironment('DEBUG_ACCESSIBILITY', defaultValue: false);
bool get DEBUG_SEMANTICS => (dotenv.env['DEBUG_SEMANTICS']?.toLowerCase() == 'true') || const bool.fromEnvironment('DEBUG_SEMANTICS', defaultValue: false);

String get TWILIO_SID => dotenv.env['TWILIO_SID'] ?? const String.fromEnvironment('TWILIO_SID');
String get TWILIO_AUTH_TOKEN => dotenv.env['TWILIO_AUTH_TOKEN'] ?? const String.fromEnvironment('TWILIO_AUTH_TOKEN');
String get TWILIO_FROM_NUMBER => dotenv.env['TWILIO_FROM_NUMBER'] ?? const String.fromEnvironment('TWILIO_FROM_NUMBER');
String get SENDGRID_API_KEY => dotenv.env['SENDGRID_API_KEY'] ?? const String.fromEnvironment('SENDGRID_API_KEY');
String get SENDGRID_FROM_EMAIL => dotenv.env['SENDGRID_FROM_EMAIL'] ?? const String.fromEnvironment('SENDGRID_FROM_EMAIL');
String get SUPABASE_SERVICE_ROLE_KEY => dotenv.env['SUPABASE_SERVICE_ROLE_KEY'] ?? const String.fromEnvironment('SUPABASE_SERVICE_ROLE_KEY');
