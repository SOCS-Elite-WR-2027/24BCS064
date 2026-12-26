import 'package:automobile/services/auth/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Registers, verifies OTP, signs in, and rejects wrong password', () async {
    final auth = LocalAuthService();
    await auth.register(
      name: 'Test Buyer',
      email: 'buyer@example.com',
      mobile: '9876543210',
      password: 'Password1',
    );
    final otp = await auth.issueLocalOtp('buyer@example.com');
    final verified = await auth.verifyOtp(email: 'buyer@example.com', code: otp);
    expect(verified.isVerified, isTrue);

    await auth.signOut();
    expect(await auth.getCurrentUser(), isNull);

    await expectLater(
      auth.signIn(email: 'buyer@example.com', password: 'WrongPassword1'),
      throwsA(isA<AuthException>()),
    );

    final signedIn = await auth.signIn(
      email: 'buyer@example.com',
      password: 'Password1',
    );
    expect(signedIn.email, 'buyer@example.com');
  });

  test('Password reset updates salted hash and invalidates old password', () async {
    final auth = LocalAuthService();
    await auth.register(
      name: 'Reset User',
      email: 'reset@example.com',
      mobile: '9876543210',
      password: 'OldPassword1',
    );
    final code = await auth.requestPasswordReset('reset@example.com');
    await auth.resetPassword(
      email: 'reset@example.com',
      code: code,
      newPassword: 'NewPassword2',
    );

    await expectLater(
      auth.signIn(email: 'reset@example.com', password: 'OldPassword1'),
      throwsA(isA<AuthException>()),
    );
    final user = await auth.signIn(
      email: 'reset@example.com',
      password: 'NewPassword2',
    );
    expect(user.name, 'Reset User');
  });
}
