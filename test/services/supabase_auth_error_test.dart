import 'package:flutter_test/flutter_test.dart';
import 'package:medibook/services/supabase_auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('friendlyAuthErrorMessage', () {
    test('maps network fetch errors to a connection message', () {
      final AuthRetryableFetchException error = AuthRetryableFetchException(
        message: 'Failed host lookup',
      );

      expect(
        friendlyAuthErrorMessage(error),
        'Could not reach Supabase. Check your connection and try again.',
      );
    });

    test('maps email_not_confirmed with and without resend hint', () {
      const AuthException error = AuthException(
        'Email not confirmed',
        code: 'email_not_confirmed',
      );

      expect(
        friendlyAuthErrorMessage(error),
        'Verify your email before signing in. Check your inbox and spam folder.',
      );
      expect(
        friendlyAuthErrorMessage(error, includeConfirmationResendHint: true),
        'Verify your email before signing in. Check your inbox and spam folder, or resend the confirmation email below.',
      );
    });

    test('maps invalid_credentials and duplicate user codes', () {
      const AuthException invalid = AuthException(
        'Invalid login credentials',
        code: 'invalid_credentials',
      );
      const AuthException duplicate = AuthException(
        'User already registered',
        code: 'user_already_exists',
      );

      expect(
        friendlyAuthErrorMessage(invalid),
        'Invalid email or password. Please check your credentials and try again.',
      );
      expect(
        friendlyAuthErrorMessage(duplicate),
        'This email may already be registered. Sign in or reset your password.',
      );
    });

    test('maps email rate limit errors', () {
      const AuthException rateLimited = AuthException(
        'Email rate limit exceeded',
        code: 'over_email_send_rate_limit',
      );

      expect(
        friendlyAuthErrorMessage(rateLimited),
        'Supabase is temporarily limiting email requests. Check your inbox and wait before trying again.',
      );
    });
  });

  group('friendlyPostgrestErrorMessage', () {
    test('identifies missing schema tables or functions', () {
      const PostgrestException missingTable = PostgrestException(
        message: "Could not find the table 'public.users' in the schema cache",
        code: 'PGRST205',
      );
      const PostgrestException missingRpc = PostgrestException(
        message: 'Could not find the function public.current_user_is_active',
        code: 'PGRST202',
      );

      expect(
        friendlyPostgrestErrorMessage(missingTable),
        'Supabase database tables are not initialized yet. Apply the MediBook SQL migrations in your Supabase project.',
      );
      expect(
        friendlyPostgrestErrorMessage(missingRpc),
        'Supabase database tables are not initialized yet. Apply the MediBook SQL migrations in your Supabase project.',
      );
    });

    test('identifies RLS permission errors and generic failures', () {
      const PostgrestException rlsDenied = PostgrestException(
        message: 'permission denied for table users',
        code: '42501',
      );
      const PostgrestException generic = PostgrestException(
        message: 'unexpected failure',
        code: 'XX000',
      );

      expect(
        friendlyPostgrestErrorMessage(
          rlsDenied,
          accountLabel: 'patient account',
        ),
        'Permission denied while accessing your patient account. Check Supabase RLS policies or contact an administrator.',
      );
      expect(
        friendlyPostgrestErrorMessage(
          generic,
          accountLabel: 'doctor account',
        ),
        'We could not verify your doctor account right now. Please try again.',
      );
    });
  });
}
