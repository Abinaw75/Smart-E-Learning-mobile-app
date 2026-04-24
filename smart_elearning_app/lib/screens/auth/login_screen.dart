import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _nameController;
  // bool _obscurePassword = true; // Managed by state
  bool _isLoading = false;
  String? _selectedRole; // Track selected role (Student or Staff)

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select your role (Student or Staff)'),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill in all fields'),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter your name'),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Call AuthService to login
      final result = await AuthService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        role: _selectedRole ?? 'Student',
      );

      if (!mounted) {
        return;
      }

      if (result['success']) {
        // Get user data and navigate to appropriate dashboard
        final currentUser = AuthService.currentUser;

        if (currentUser == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to load user data'),
              backgroundColor: AppTheme.errorColor,
              behavior: SnackBarBehavior.floating,
            ),
          );
          setState(() {
            _isLoading = false;
          });
          return;
        }

        // Create user object
        final user = User(
          id: currentUser['id'] ?? '',
          name: currentUser['name'] ?? '',
          email: currentUser['email'] ?? '',
          role: currentUser['role'] ?? 'Student',
        );

        // Route to appropriate dashboard based on role
        if (currentUser['role'] == 'Student') {
          await Navigator.of(context).pushNamedAndRemoveUntil(
            '/dashboard',
            (route) => false,
            arguments: user,
          );
        } else if (currentUser['role'] == 'Staff' ||
            currentUser['role'] == 'Admin') {
          await Navigator.of(context).pushNamedAndRemoveUntil(
            '/staff-dashboard',
            (route) => false,
          );
        }

        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Welcome, ${user.name}!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      } else {
        // Login failed - show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Login failed'),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } on Exception catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: AppTheme.errorColor,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SingleChildScrollView(
          child: SizedBox(
            height: MediaQuery.of(context).size.height,
            child: Column(
              children: [
                // Professional Header with Gradient
                Expanded(
                  flex: 2,
                  child: GradientBackground(
                    colors: const [
                      AppTheme.primaryColor,
                      AppTheme.secondaryColor,
                    ],
                    child: Stack(
                      children: [
                        // Decorative circles
                        Positioned(
                          top: -50,
                          right: -50,
                          child: Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                        ),
                        // Content
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.school_rounded,
                                  color: Colors.white,
                                  size: 60,
                                ),
                              )
                                  .animate()
                                  .fadeIn(duration: 600.ms)
                                  .scale(begin: const Offset(0.8, 0.8)),
                              const SizedBox(height: 24),
                              Text(
                                'Smart E-Learning',
                                style: GoogleFonts.poppins(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              )
                                  .animate()
                                  .fadeIn(duration: 700.ms, delay: 100.ms),
                              const SizedBox(height: 8),
                              Text(
                                'Unlock Your Potential',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              )
                                  .animate()
                                  .fadeIn(duration: 700.ms, delay: 200.ms),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Form Section
                Expanded(
                  flex: 3,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Step 1: Role Selection
                          if (_selectedRole == null) ...[
                            Text(
                              'Choose Your Role',
                              style: Theme.of(context).textTheme.headlineMedium,
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 300.ms)
                                .slideX(begin: -0.2),
                            const SizedBox(height: 8),
                            Text(
                              'Select whether you\'re a student '
                              'or staff member',
                              style: Theme.of(context).textTheme.bodyMedium,
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 400.ms)
                                .slideX(begin: -0.2),
                            const SizedBox(height: 32),
                            // Student Role Card
                            _RoleCard(
                              role: 'Student',
                              icon: Icons.school_rounded,
                              title: 'Student',
                              description:
                                  'Access courses, videos, and quizzes',
                              backgroundColor: AppTheme.primaryColor,
                              isSelected: _selectedRole == 'Student',
                              onTap: () {
                                setState(() => _selectedRole = 'Student');
                              },
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 500.ms)
                                .slideY(begin: 0.2),
                            const SizedBox(height: 16),
                            // Staff Role Card
                            _RoleCard(
                              role: 'Staff',
                              icon: Icons.admin_panel_settings_rounded,
                              title: 'Staff',
                              description:
                                  'Manage courses and student progress',
                              backgroundColor: AppTheme.secondaryColor,
                              isSelected: _selectedRole == 'Staff',
                              onTap: () {
                                setState(() => _selectedRole = 'Staff');
                              },
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 600.ms)
                                .slideY(begin: 0.2),
                            const SizedBox(height: 24),
                          ]
                          // Step 2: Login Form (shown after role selection)
                          else ...[
                            // Back button
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: () {
                                  setState(() => _selectedRole = null);
                                },
                                icon: const Icon(Icons.arrow_back_rounded),
                                label: const Text('Change Role'),
                              ),
                            )
                                .animate()
                                .fadeIn(duration: 400.ms)
                                .slideX(begin: -0.2),
                            const SizedBox(height: 8),
                            // Role Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedRole == 'Student'
                                    ? AppTheme.primaryColor
                                        .withValues(alpha: 0.1)
                                    : AppTheme.secondaryColor
                                        .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _selectedRole == 'Student'
                                      ? AppTheme.primaryColor
                                          .withValues(alpha: 0.3)
                                      : AppTheme.secondaryColor
                                          .withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _selectedRole == 'Student'
                                        ? Icons.school_rounded
                                        : Icons.admin_panel_settings_rounded,
                                    color: _selectedRole == 'Student'
                                        ? AppTheme.primaryColor
                                        : AppTheme.secondaryColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Logging in as $_selectedRole',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _selectedRole == 'Student'
                                          ? AppTheme.primaryColor
                                          : AppTheme.secondaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            )
                                .animate()
                                .fadeIn(duration: 400.ms)
                                .slideY(begin: -0.1),
                            const SizedBox(height: 24),
                            Text(
                              'Login to your account',
                              style: Theme.of(context).textTheme.headlineMedium,
                            )
                                .animate()
                                .fadeIn(duration: 600.ms)
                                .slideX(begin: -0.2),
                            const SizedBox(height: 8),
                            Text(
                              'Enter your credentials to continue',
                              style: Theme.of(context).textTheme.bodyMedium,
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 100.ms)
                                .slideX(begin: -0.2),
                            const SizedBox(height: 24),
                            ProfessionalTextField(
                              label: 'Full Name',
                              hintText: 'Enter your full name',
                              controller: _nameController,
                              prefixIcon: Icons.person_outlined,
                              keyboardType: TextInputType.name,
                              validator: (value) {
                                if (value?.isEmpty ?? true) {
                                  return 'Please enter your name';
                                }
                                return null;
                              },
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 100.ms)
                                .slideY(begin: 0.2),
                            const SizedBox(height: 16),
                            ProfessionalTextField(
                              label: 'Email Address',
                              hintText: 'you@example.com',
                              controller: _emailController,
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value?.isEmpty ?? true) {
                                  return 'Please enter your email';
                                }
                                return null;
                              },
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 200.ms)
                                .slideY(begin: 0.2),
                            const SizedBox(height: 16),
                            ProfessionalTextField(
                              label: 'Password',
                              hintText: 'Enter your password',
                              controller: _passwordController,
                              prefixIcon: Icons.lock_outlined,
                              obscureText: true,
                              showPasswordToggle: true,
                              validator: (value) {
                                if (value?.isEmpty ?? true) {
                                  return 'Please enter your password';
                                }
                                return null;
                              },
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 300.ms)
                                .slideY(begin: 0.2),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {},
                                child: const Text('Forgot Password?'),
                              ),
                            ).animate().fadeIn(duration: 600.ms, delay: 400.ms),
                            const SizedBox(height: 24),
                            PrimaryButton(
                              label: 'Login',
                              onPressed: _handleLogin,
                              isLoading: _isLoading,
                            )
                                .animate()
                                .fadeIn(duration: 600.ms, delay: 500.ms)
                                .slideY(begin: 0.2),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Don't have an account? ",
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pushNamed('/signup');
                                  },
                                  child: Text(
                                    'Sign up',
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ).animate().fadeIn(duration: 600.ms, delay: 600.ms),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _RoleCard extends StatefulWidget {
  const _RoleCard({
    required this.role,
    required this.icon,
    required this.title,
    required this.description,
    required this.backgroundColor,
    required this.isSelected,
    required this.onTap,
  });
  final String role;
  final IconData icon;
  final String title;
  final String description;
  final Color backgroundColor;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: widget.isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    widget.backgroundColor,
                    widget.backgroundColor.withValues(alpha: 0.8),
                  ],
                )
              : null,
          color: !widget.isSelected
              ? (isDark
                  ? AppTheme.darkCardBg.withValues(alpha: 0.5)
                  : Colors.grey[100])
              : null,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.isSelected
                ? Colors.transparent
                : widget.backgroundColor.withValues(alpha: 0.3),
            width: widget.isSelected ? 0 : 2,
          ),
          boxShadow: widget.isSelected
              ? [
                  BoxShadow(
                    color: widget.backgroundColor.withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: widget.isSelected
                          ? Colors.white.withValues(alpha: 0.2)
                          : widget.backgroundColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      widget.icon,
                      color: widget.isSelected
                          ? Colors.white
                          : widget.backgroundColor,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Text Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: widget.isSelected
                                ? Colors.white
                                : (isDark
                                    ? AppTheme.darkText
                                    : AppTheme.lightText),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.description,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: widget.isSelected
                                ? Colors.white.withValues(alpha: 0.85)
                                : (isDark
                                    ? AppTheme.darkHint
                                    : AppTheme.lightHint),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Checkmark
                  if (widget.isSelected)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
