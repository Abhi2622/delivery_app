import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';

enum AuthStatus { initial, loading, codeSent, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final LoginUsecase loginUsecase;
  final RegisterUsecase registerUsecase;
  final LogoutUsecase logoutUsecase;
  final AuthRepository authRepository;

  AuthProvider({
    required this.loginUsecase,
    required this.registerUsecase,
    required this.logoutUsecase,
    required this.authRepository,
  });

  AuthStatus _status = AuthStatus.initial;
  User? _user;
  String? _errorMessage;
  String? _verificationId;
  int? _resendToken;

  /// Called once on app startup to restore Firebase session + refresh backend JWT.
  Future<void> checkAuthState() async {
    final fbUser = fb.FirebaseAuth.instance.currentUser;
    if (fbUser != null) {
      try {
        final result = await authRepository.phoneAuth(
          fbUser.phoneNumber ?? '',
          fbUser.displayName ?? 'User',
        );
        _user = result.user;
        _status = AuthStatus.authenticated;
      } catch (_) {
        // Backend unreachable — still mark authenticated so UI loads
        _user = User(
          id: 0,
          name: fbUser.displayName ?? '',
          email: fbUser.email ?? '',
          phone: fbUser.phoneNumber ?? '',
          role: 'customer',
        );
        _status = AuthStatus.authenticated;
      }
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  AuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// Step 1 — send OTP to [phoneNumber] (e.g. "+919876543210")
  Future<void> sendOtp(String phoneNumber) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    await fb.FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      forceResendingToken: _resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (fb.PhoneAuthCredential credential) async {
        // Auto-retrieved on Android — sign in immediately
        await _signInWithCredential(credential);
      },
      verificationFailed: (fb.FirebaseAuthException e) {
        _errorMessage = _firebaseError(e);
        _status = AuthStatus.error;
        notifyListeners();
      },
      codeSent: (String verificationId, int? resendToken) {
        _verificationId = verificationId;
        _resendToken = resendToken;
        _status = AuthStatus.codeSent;
        notifyListeners();
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        _verificationId = verificationId;
      },
    );
  }

  /// Step 2 — verify the [smsCode] entered by the user
  Future<void> verifyOtp(String smsCode) async {
    if (_verificationId == null) {
      _errorMessage = 'Session expired. Please request a new OTP.';
      _status = AuthStatus.error;
      notifyListeners();
      return;
    }

    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final credential = fb.PhoneAuthProvider.credential(
      verificationId: _verificationId!,
      smsCode: smsCode,
    );
    await _signInWithCredential(credential);
  }

  Future<void> _signInWithCredential(fb.PhoneAuthCredential credential) async {
    try {
      final userCredential =
          await fb.FirebaseAuth.instance.signInWithCredential(credential);
      final fbUser = userCredential.user!;

      // Exchange Firebase session for backend JWT
      final result = await authRepository.phoneAuth(
        fbUser.phoneNumber ?? '',
        fbUser.displayName ?? 'User',
      );
      _user = result.user;
      _status = AuthStatus.authenticated;
    } on fb.FirebaseAuthException catch (e) {
      _errorMessage = _firebaseError(e);
      _status = AuthStatus.error;
    } catch (e) {
      _errorMessage = 'Something went wrong. Please try again.';
      _status = AuthStatus.error;
    }
    notifyListeners();
  }

  Future<void> register(String name, String email, String phone, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await registerUsecase(name, email, phone, password);
      _user = result.user;
      _status = AuthStatus.authenticated;
    } catch (e) {
      _errorMessage = _parseError(e);
      _status = AuthStatus.error;
    }
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await fb.FirebaseAuth.instance.signOut();
      await logoutUsecase();
    } finally {
      _user = null;
      _verificationId = null;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  String _firebaseError(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-phone-number':
        return 'Invalid phone number format.';
      case 'too-many-requests':
        return 'Too many requests. Please try again later.';
      case 'invalid-verification-code':
        return 'Incorrect OTP. Please try again.';
      case 'session-expired':
        return 'OTP expired. Please request a new one.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }

  String _parseError(Object e) {
    final msg = e.toString();
    if (msg.contains('invalid credentials')) return 'Invalid credentials';
    if (msg.contains('email already registered')) return 'Email already in use';
    if (msg.contains('SocketException') || msg.contains('Connection')) return 'No internet connection';
    return 'Something went wrong. Please try again.';
  }
}
