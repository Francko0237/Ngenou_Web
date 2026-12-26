import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/supabase/providers.dart';
import '../../../core/theme/app_colors.dart';

/// Écran de connexion sécurisé de l'espace d'administration (/admin/login)
class AdminLoginPage extends ConsumerStatefulWidget {
  const AdminLoginPage({super.key});

  @override
  ConsumerState<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends ConsumerState<AdminLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _isCheckingSession = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  // Protection contre le brute force
  int _failedAttempts = 0;
  int _lockoutSeconds = 0;
  Timer? _lockoutTimer;
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();

    // Écouter les changements d'authentification (retour OAuth Google asynchrone)
    final authRepo = ref.read(authRepositoryProvider);
    _authSub = authRepo.authStateChanges.listen((authState) {
      if (!mounted) return;
      if (authState.event == AuthChangeEvent.signedIn ||
          authState.event == AuthChangeEvent.tokenRefreshed) {
        if (!_isLoading) {
          _verifyExistingSession();
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _inspectInitialQueryError();
      _verifyExistingSession();
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _lockoutTimer?.cancel();
    super.dispose();
  }

  void _inspectInitialQueryError() {
    final error = GoRouterState.of(context).uri.queryParameters['error'];
    final errorDesc =
        GoRouterState.of(context).uri.queryParameters['error_description'];
    if (error == 'unauthorized') {
      setState(() {
        _errorMessage =
            'Accès refusé : ce compte ne dispose pas des privilèges administrateur.';
      });
    } else if (error != null && error.isNotEmpty) {
      setState(() {
        _errorMessage = errorDesc?.isNotEmpty == true
            ? 'Échec de la connexion Google : $errorDesc'
            : 'La connexion Google a été annulée ou refusée.';
      });
    }
  }

  /// Vérifie la session existante (utile juste après la redirection Google OAuth).
  Future<void> _verifyExistingSession() async {
    if (_isCheckingSession) return;
    final authRepo = ref.read(authRepositoryProvider);
    if (authRepo.currentSession == null) return;

    setState(() {
      _isCheckingSession = true;
      _errorMessage = null;
    });

    try {
      final isAdmin = await authRepo.verifyIsAdmin();
      if (!mounted) return;
      if (isAdmin) {
        _failedAttempts = 0;
        context.go('/admin');
      } else {
        await authRepo.signOut();
        if (!mounted) return;
        setState(() {
          _errorMessage =
              'Accès refusé : ce compte Google ne dispose pas des privilèges administrateur.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Impossible de vérifier les droits admin : $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingSession = false;
          _isGoogleLoading = false;
        });
      }
    }
  }

  void _startLockout(int seconds) {
    setState(() {
      _lockoutSeconds = seconds;
      _errorMessage =
          'Trop de tentatives infructueuses. Veuillez patienter $_lockoutSeconds secondes.';
    });

    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_lockoutSeconds <= 1) {
        timer.cancel();
        setState(() {
          _lockoutSeconds = 0;
          _errorMessage = null;
        });
      } else {
        setState(() {
          _lockoutSeconds--;
          _errorMessage =
              'Trop de tentatives infructueuses. Veuillez patienter $_lockoutSeconds secondes.';
        });
      }
    });
  }

  Future<void> _handleGoogleLogin() async {
    if (_isLoading || _isGoogleLoading || _isCheckingSession) return;

    setState(() {
      _isGoogleLoading = true;
      _errorMessage = null;
    });

    try {
      final authRepo = ref.read(authRepositoryProvider);
      final launched = await authRepo.signInWithGoogle();
      if (!launched && mounted) {
        setState(() {
          _isGoogleLoading = false;
          _errorMessage =
              'Impossible d\'ouvrir la fenêtre de connexion Google.';
        });
      }
    } on AuthException catch (e) {
      if (mounted) {
        setState(() {
          _isGoogleLoading = false;
          _errorMessage = 'Erreur Google OAuth : ${e.message}';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isGoogleLoading = false;
          _errorMessage = 'Erreur de connexion Google : $e';
        });
      }
    }
  }

  Future<void> _handleLogin() async {
    if (_lockoutSeconds > 0 || _isGoogleLoading || _isCheckingSession) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.signInWithEmailPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      // Vérifier si l'utilisateur a le rôle 'admin' dans profiles
      final isAdmin = await authRepo.verifyIsAdmin();
      if (!isAdmin) {
        await authRepo.signOut();
        _failedAttempts++;
        if (_failedAttempts >= 5) {
          _startLockout(30);
        } else {
          setState(() {
            _errorMessage =
                'Accès refusé : ce compte ne dispose pas des privilèges administrateur.';
          });
        }
        return;
      }

      _failedAttempts = 0;

      if (mounted) {
        context.go('/admin');
      }
    } on AuthException catch (e) {
      _failedAttempts++;
      if (_failedAttempts >= 5) {
        _startLockout(30);
      } else {
        setState(() {
          _errorMessage = e.message.contains('Invalid login credentials')
              ? 'Identifiants incorrects (email ou mot de passe invalide).'
              : e.message;
        });
      }
    } catch (e) {
      _failedAttempts++;
      setState(() {
        _errorMessage = 'Erreur de connexion : $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLocked = _lockoutSeconds > 0;
    final isBusy = _isLoading || _isGoogleLoading || _isCheckingSession;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Container(
              padding: const EdgeInsets.all(36),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.cardBorder, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 40,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // En-tête
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.cyan.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset(
                          'assets/images/logo.png',
                          width: 48,
                          height: 48,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.lock_rounded,
                            color: AppColors.cyan,
                            size: 36,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Center(
                      child: Text(
                        'Espace Administration',
                        style: TextStyle(
                          fontFamily: 'Fraunces',
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Center(
                      child: Text(
                        'Gestion des versions et fonctionnalités Ngenou',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Message d'erreur
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.error,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Bouton Google Sign-In
                    OutlinedButton(
                      onPressed: isBusy ? null : _handleGoogleLogin,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 18,
                        ),
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1F2937),
                        disabledBackgroundColor:
                            Colors.white.withValues(alpha: 0.6),
                        side: BorderSide(
                          color: AppColors.cardBorder.withValues(alpha: 0.7),
                          width: 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: (_isGoogleLoading || _isCheckingSession)
                          ? const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Connexion en cours…',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(20, 20),
                                  painter: _GoogleLogoPainter(),
                                ),
                                const SizedBox(width: 12),
                                const Text(
                                  'Continuer avec Google',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 22),

                    // Séparateur "ou"
                    const Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: AppColors.cardBorder,
                            thickness: 1,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Text(
                            'OU',
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: AppColors.cardBorder,
                            thickness: 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),

                    // Champ Email
                    const Text(
                      'Adresse email administrateur',
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      enabled: !isBusy && !isLocked,
                      decoration: const InputDecoration(
                        hintText: 'admin@ngenou.com',
                        prefixIcon: Icon(Icons.email_outlined,
                            color: AppColors.textMuted, size: 20),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Veuillez renseigner votre adresse email';
                        }
                        if (!value.contains('@')) {
                          return 'Format d\'email invalide';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Champ Mot de passe
                    const Text(
                      'Mot de passe',
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      enabled: !isBusy && !isLocked,
                      decoration: InputDecoration(
                        hintText: '••••••••••••',
                        prefixIcon: const Icon(Icons.lock_outline_rounded,
                            color: AppColors.textMuted, size: 20),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.textMuted,
                            size: 20,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez renseigner votre mot de passe';
                        }
                        return null;
                      },
                      onFieldSubmitted: (_) => _handleLogin(),
                    ),
                    const SizedBox(height: 28),

                    // Bouton de connexion email/mot de passe
                    ElevatedButton(
                      onPressed: (isBusy || isLocked) ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        backgroundColor: AppColors.cyan,
                        foregroundColor: AppColors.background,
                        disabledBackgroundColor: AppColors.cardBorder,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.background,
                              ),
                            )
                          : Text(
                              isLocked
                                  ? 'Bloqué ($_lockoutSeconds s)'
                                  : 'Se connecter',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),

                    // Lien retour discret
                    Center(
                      child: TextButton.icon(
                        onPressed: () => context.go('/'),
                        icon: const Icon(Icons.arrow_back_rounded,
                            size: 16, color: AppColors.textMuted),
                        label: const Text(
                          'Retour au site public',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Logo vectoriel officiel Google ("G" quadrichrome) sans asset externe requis.
class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    final blue = Paint()..color = const Color(0xFF4285F4);
    final green = Paint()..color = const Color(0xFF34A853);
    final yellow = Paint()..color = const Color(0xFFFBBC05);
    final red = Paint()..color = const Color(0xFFEA4335);

    final bluePath = Path()
      ..moveTo(22.56, 12.25)
      ..cubicTo(22.56, 11.47, 22.49, 10.72, 22.36, 10.0)
      ..lineTo(12.0, 10.0)
      ..lineTo(12.0, 14.26)
      ..lineTo(17.92, 14.26)
      ..cubicTo(17.66, 15.63, 16.88, 16.79, 15.71, 17.57)
      ..lineTo(15.71, 20.34)
      ..lineTo(19.28, 20.34)
      ..cubicTo(21.36, 18.42, 22.56, 15.6, 22.56, 12.25)
      ..close();
    canvas.drawPath(bluePath, blue);

    final greenPath = Path()
      ..moveTo(12.0, 23.0)
      ..cubicTo(14.97, 23.0, 17.46, 22.02, 19.28, 20.34)
      ..lineTo(15.71, 17.57)
      ..cubicTo(14.73, 18.23, 13.48, 18.63, 12.0, 18.63)
      ..cubicTo(9.14, 18.63, 6.71, 16.7, 5.84, 14.1)
      ..lineTo(2.18, 14.1)
      ..lineTo(2.18, 16.94)
      ..cubicTo(3.99, 20.53, 7.7, 23.0, 12.0, 23.0)
      ..close();
    canvas.drawPath(greenPath, green);

    final yellowPath = Path()
      ..moveTo(5.84, 14.09)
      ..cubicTo(5.62, 13.43, 5.49, 12.73, 5.49, 12.0)
      ..cubicTo(5.49, 11.27, 5.62, 10.57, 5.84, 9.91)
      ..lineTo(5.84, 7.07)
      ..lineTo(2.18, 7.07)
      ..cubicTo(1.43, 8.55, 1.0, 10.22, 1.0, 12.0)
      ..cubicTo(1.0, 13.78, 1.43, 15.45, 2.18, 16.93)
      ..lineTo(5.84, 14.09)
      ..close();
    canvas.drawPath(yellowPath, yellow);

    final redPath = Path()
      ..moveTo(12.0, 5.38)
      ..cubicTo(13.62, 5.38, 15.06, 5.94, 16.21, 7.02)
      ..lineTo(19.36, 3.87)
      ..cubicTo(17.45, 2.09, 14.97, 1.0, 12.0, 1.0)
      ..cubicTo(7.7, 1.0, 3.99, 3.47, 2.18, 7.07)
      ..lineTo(5.84, 9.91)
      ..cubicTo(6.71, 7.31, 9.14, 5.38, 12.0, 5.38)
      ..close();
    canvas.drawPath(redPath, red);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
