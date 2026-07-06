import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:select_dashboard/core/params/login_params.dart';
import 'package:select_dashboard/core/themes/app_text_styles.dart';
import 'package:select_dashboard/core/utils/base_state.dart';
import 'package:select_dashboard/core/routes/route_paths.dart';
import 'package:select_dashboard/core/databases/cache/cache_helper.dart';
import 'package:select_dashboard/core/utils/strings.dart';
import 'package:select_dashboard/core/widgets/snackbar_service.dart';
import 'package:select_dashboard/features/auth/domain/entities/login_entity.dart';
import 'package:select_dashboard/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:select_dashboard/features/auth/presentation/widgets/language_dropdown_widget.dart';
import 'package:select_dashboard/features/auth/presentation/widgets/login_brand_widget.dart';
import 'package:select_dashboard/features/auth/presentation/widgets/login_card.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      body: BlocConsumer<AuthBloc, BaseState<LoginEntity>>(
        listener: (context, state) {
          if (state.isError) {
            SnackbarService.showError(
              context,
              message: state.errorMessage,
              title: 'loginFailed'.tr(),
            );
          } else if (state.isSuccess) {
            _handleAuthSuccess();
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              Positioned.fill(
                child: SvgPicture.asset(
                  'assets/images/background_image.svg',
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: isSmallScreen ? 16.0 : 24.0,
                right: isSmallScreen ? 16.0 : 24.0,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: const LanguageDropdownButton(),
                ),
              ),
              // Main login content
              Center(
                child: SingleChildScrollView(
                  padding: .all(isSmallScreen ? 20.0 : 40.0),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440.0),
                        child: Column(
                          mainAxisSize: .min,
                          children: [
                            const LoginBrandSection(),
                            const SizedBox(height: 5.0),
                            LoginCard(
                              formKey: _formKey,
                              emailController: _emailController,
                              passwordController: _passwordController,
                              rememberMe: _rememberMe,
                              isLoading: state.isLoading,
                              onRememberChanged: (value) {
                                setState(() => _rememberMe = value);
                              },
                              onLoginPressed: _login,
                              onForgotPassword: () {},
                              onGooglePressed: () {},
                              onMicrosoftPressed: () {},
                              onSignUpPressed: () {},
                            ),
                            const SizedBox(height: 20.0),
                            Text('© ${DateTime.now().year} ${'allRightsReserved'.tr()}',
                                style: AppTextStyles.bodySmall(context).copyWith(color: Colors.grey))
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
        LoginEvent(
          params: LoginParams(
            username: _emailController.text,
            password: _passwordController.text,
          ),
        ),
      );
    }
  }

  void _handleAuthSuccess() async {
    await CacheHelper().saveData(
      key: Strings.LOGGED_KEY,
      value: 'true',
    );

    await CacheHelper().saveData(
      key: Strings.REMEMBER_ME_KEY,
      value: _rememberMe ? 'true' : 'false',
    );

    if (!mounted) return;
    context.go(RoutePaths.dashboard);
  }

}
