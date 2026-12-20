import 'package:auth/core/services/session_storage_service.dart';
import 'package:auth/core/utils/validators.dart';
import 'package:auth/features/auth/presentation/pages/register_page.dart';
import 'package:auth/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:auth/features/auth/services/auth_service.dart';
import 'package:flutter/material.dart';

/// Halaman login menggunakan email, password, dan opsi "Simpan login".
class LoginPage extends StatefulWidget {
  /// Membuat [LoginPage] dengan dependensi opsional untuk testing.
  const LoginPage({
    super.key,
    this.authService,
    this.sessionStorage,
  });

  /// Service autentikasi Firebase.
  final AuthService? authService;

  /// Service penyimpanan preferensi login lokal.
  final SessionStorageService? sessionStorage;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final AuthService _authService;
  late final SessionStorageService _sessionStorage;
  bool _obscurePassword = true;
  bool _saveLogin = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _sessionStorage = widget.sessionStorage ?? SessionStorageService();
    _loadSavedLogin();
  }

  /// Memuat status "Simpan login" dan email tersimpan dari SharedPreferences.
  Future<void> _loadSavedLogin() async {
    final saveLogin = await _sessionStorage.isSaveLoginEnabled();
    final savedEmail = await _sessionStorage.getSavedEmail();
    if (!mounted) return;
    setState(() {
      _saveLogin = saveLogin;
      if (savedEmail != null && savedEmail.isNotEmpty) {
        _emailController.text = savedEmail;
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Memvalidasi form, melakukan login ke Firebase, lalu menyimpan sesi ke SharedPreferences.
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    try {
      await _authService.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      await _sessionStorage.saveLoginSession(
        email: _emailController.text,
        saveLogin: _saveLogin,
      );
    } on AuthException catch (e) {
      _showSnackBar(e.message, isError: true);
    } catch (_) {
      _showSnackBar('Terjadi kesalahan tak terduga.', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Mengirim email reset password ke alamat email yang diisi di form.
  Future<void> _resetPassword() async {
    final emailError = Validators.email(_emailController.text);
    if (emailError != null) {
      _showSnackBar('Masukkan email yang valid terlebih dahulu.', isError: true);
      return;
    }

    try {
      await _authService.sendPasswordResetEmail(email: _emailController.text);
      _showSnackBar('Link reset password telah dikirim ke email Anda.');
    } on AuthException catch (e) {
      _showSnackBar(e.message, isError: true);
    }
  }

  /// Menampilkan notifikasi singkat di bagian bawah layar.
  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final form = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Selamat Datang',
            style: theme.textTheme.headlineMedium?.copyWith(
              color: const Color(0xFF171A2B),
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Masuk untuk melanjutkan ke workspace Anda',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: const Color(0xFF74778A),
            ),
          ),
          const SizedBox(height: 32),
          AuthTextField(
            controller: _emailController,
            label: 'Email',
            hint: 'nama@email.com',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validators.email,
          ),
          const SizedBox(height: 16),
          AuthTextField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Minimal 6 karakter',
            prefixIcon: Icons.lock_outlined,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            validator: Validators.password,
            onFieldSubmitted: (_) => _submit(),
            suffixIcon: IconButton(
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: CheckboxListTile(
                  value: _saveLogin,
                  onChanged: _isLoading
                      ? null
                      : (value) =>
                          setState(() => _saveLogin = value ?? false),
                  title: const Text('Simpan login'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
              ),
              TextButton(
                onPressed: _isLoading ? null : _resetPassword,
                child: const Text('Lupa password?'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _isLoading ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: const Color(0xFF6C63FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Masuk',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Belum punya akun?'),
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const RegisterPage(),
                          ),
                        ),
                child: const Text('Daftar'),
              ),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 850;
          final panel = ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: form,
          );
          if (!isDesktop) {
            return SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: panel,
                ),
              ),
            );
          }
          return Row(
            children: [
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF171A2B), Color(0xFF292D4D)],
                    ),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(56),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.bolt_rounded,
                                color: Color(0xFFAAA6FF),
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Nexus Workspace',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'Atur ide dan catatan\njadi lebih terstruktur.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 42,
                            height: 1.12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.5,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Satu tempat aman untuk menyimpan, mengelola,\ndan melanjutkan pekerjaan Anda.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 16,
                            height: 1.6,
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 32,
                    ),
                    child: panel,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
