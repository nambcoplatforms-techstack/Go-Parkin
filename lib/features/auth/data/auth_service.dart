import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      return _auth.signInWithPopup(provider);
    }

    final google = GoogleSignIn.instance;

    await google.initialize();

    final account = await google.authenticate();

    final googleAuth = account.authentication;

    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    return _auth.signInWithCredential(credential);
  }

  Future<void> sendPhoneOtp({
    required String phone,
    required Function(String verificationId) onCodeSent,
    required Function(FirebaseAuthException error) onError,
  }) async {
    if (kIsWeb) {
      try {
        final confirmation = await _auth.signInWithPhoneNumber(phone);
        // Store confirmation for use on the OTP screen.
        _webConfirmation = confirmation;
        onCodeSent('web-confirmation');
      } on FirebaseAuthException catch (e) {
        onError(e);
      }
      return;
    }

    await _auth.verifyPhoneNumber(
      phoneNumber: phone,
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: onError,
      codeSent: (verificationId, _) {
        onCodeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (verificationId) {
        onCodeSent(verificationId);
      },
    );
  }

  ConfirmationResult? _webConfirmation;

  Future<UserCredential> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    if (kIsWeb) {
      final confirmation = _webConfirmation;
      if (confirmation == null) {
        throw FirebaseAuthException(
          code: 'missing-confirmation',
          message: 'Request a new OTP.',
        );
      }
      return confirmation.confirm(smsCode);
    }

    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );

    return _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await _auth.signOut();

    if (!kIsWeb) {
      await GoogleSignIn.instance.signOut();
    }
  }

  Stream<User?> get authStateChanges =>
      _auth.authStateChanges();
}