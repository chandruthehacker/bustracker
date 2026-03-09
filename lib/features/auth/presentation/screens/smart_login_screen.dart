import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bustracker/core/widgets/glassmorphic_container.dart';
import 'package:bustracker/features/auth/presentation/providers/auth_controller_provider.dart';

class SmartLoginScreen extends ConsumerStatefulWidget {
  const SmartLoginScreen({super.key});

  @override
  ConsumerState<SmartLoginScreen> createState() => _SmartLoginScreenState();
}

class _SmartLoginScreenState extends ConsumerState<SmartLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  bool _obscurePassword = true;

  /// Track the current step locally so that step transitions are
  /// explicit — this prevents the entire Scaffold from rebuilding
  /// on every AuthState emission (isLoading toggling, error changes).
  LoginStep _currentStep = LoginStep.enterEmail;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listen for step changes only — avoid watching the entire AuthState
    // which would rebuild the full widget tree and steal focus.
    ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (next.step != _currentStep) {
        setState(() => _currentStep = next.step);
      }
    });

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
        children: [
          // Vibrant Gradient Background — Deep Indigo → Purple → Dark Navy
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0A0E1A), // Deep navy
                  Color(0xFF2D1B69), // Deep violet
                  Color(0xFF4F46E5), // Electric indigo
                ],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
            ),
          ),
          // Amber glow overlay (top-right)
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFC107).withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.directions_bus_filled,
                      size: 80,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Smart Bus Tracker',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Glassmorphic Login Card
                    GlassmorphicContainer(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Error banner — scoped Consumer so only this
                          // part rebuilds when error changes.
                          Consumer(builder: (context, ref, _) {
                            final error =
                                ref.watch(authControllerProvider).error;
                            if (error == null) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color:
                                      Colors.redAccent.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  error,
                                  style:
                                      const TextStyle(color: Colors.white),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            );
                          }),

                          if (_currentStep == LoginStep.enterEmail)
                            _buildEmailField()
                          else if (_currentStep == LoginStep.enterPassword)
                            _buildPasswordField()
                          else if (_currentStep == LoginStep.chooseRole)
                            _buildRoleSelection(context),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Demo Accounts
                    const Text(
                      'OR QUICK DEMO LOGIN',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        _demoButton(
                          'Passenger',
                          Icons.person,
                          () => ref
                              .read(authControllerProvider.notifier)
                              .demoPassengerLogin(),
                        ),
                        _demoButton(
                          'Driver',
                          Icons.drive_eta,
                          () => ref
                              .read(authControllerProvider.notifier)
                              .demoDriverLogin(),
                        ),
                        _demoButton(
                          'Admin',
                          Icons.admin_panel_settings,
                          () => ref
                              .read(authControllerProvider.notifier)
                              .demoAdminLogin(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildEmailField() {
    return Column(
        children: [
          TextField(
            controller: _emailController,
            focusNode: _emailFocusNode,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            autofillHints: const <String>[],
            enableSuggestions: false,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: 'Enter your email',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
              prefixIcon: const Icon(Icons.email, color: Colors.white70),
              filled: true,
              fillColor: Colors.black.withValues(alpha: 0.2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 24),
          // Only the button needs to rebuild for isLoading
          Consumer(builder: (context, ref, _) {
            final isLoading = ref.watch(
              authControllerProvider.select((s) => s.isLoading),
            );
            return ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () => ref
                      .read(authControllerProvider.notifier)
                      .checkEmail(_emailController.text.trim()),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF4F46E5),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(),
                    )
                  : const Text(
                      'Continue',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            );
          }),
        ],
    );
  }

  Widget _buildPasswordField() {
    final controller = ref.read(authControllerProvider.notifier);
    final email = ref.read(authControllerProvider).email;
    return Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => controller.resetStep(),
              ),
              Expanded(
                child: Text(
                  email,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => controller.goToRegister(),
              child: const Text(
                'New here? Register instead',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            autofocus: true,
            style: const TextStyle(color: Colors.white),
            obscureText: _obscurePassword,
            autofillHints: const <String>[],
            enableSuggestions: false,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: 'Enter your password',
              hintStyle:
                  TextStyle(color: Colors.white.withValues(alpha: 0.6)),
              prefixIcon: const Icon(Icons.lock, color: Colors.white70),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  color: Colors.white54,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              filled: true,
              fillColor: Colors.black.withValues(alpha: 0.2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) =>
                controller.login(_passwordController.text),
          ),
          const SizedBox(height: 24),
          // Only the button needs to rebuild for isLoading
          Consumer(builder: (context, ref, _) {
            final isLoading = ref.watch(
              authControllerProvider.select((s) => s.isLoading),
            );
            return ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () => ref
                      .read(authControllerProvider.notifier)
                      .login(_passwordController.text),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF4F46E5),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(),
                    )
                  : const Text(
                      'Login',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            );
          }),
        ],
    );
  }

  Widget _buildRoleSelection(BuildContext context) {
    final email = ref.read(authControllerProvider).email;
    return Column(
      children: [
        const Text(
          "We couldn't find an account for this email. Would you like to register?",
          style: TextStyle(color: Colors.white, fontSize: 16),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () {
            context.push('/register-passenger', extra: email);
          },
          icon: const Icon(Icons.person, color: Colors.white),
          label: const Text(
            'Register as Passenger',
            style: TextStyle(color: Colors.white),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.white),
            minimumSize: const Size(double.infinity, 50),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            context.push('/register-driver', extra: email);
          },
          icon: const Icon(Icons.drive_eta, color: Colors.white),
          label: const Text(
            'Register as Driver',
            style: TextStyle(color: Colors.white),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.white),
            minimumSize: const Size(double.infinity, 50),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () =>
              ref.read(authControllerProvider.notifier).resetStep(),
          child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
        ),
      ],
    );
  }

  Widget _demoButton(String text, IconData icon, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.2),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
    );
  }
}
