import 'package:aezakmi/core/gen/assets.dart';
import 'package:aezakmi/core/getit/get_injection.dart';
import 'package:aezakmi/core/widget/app_button.dart';
import 'package:aezakmi/core/widget/app_colors.dart';
import 'package:aezakmi/core/widget/app_text_widget.dart';
import 'package:aezakmi/core/widget/text_styles.dart';
import 'package:aezakmi/features/bloc/auth/auth_bloc.dart';
import 'package:aezakmi/features/bloc/auth/auth_event.dart';
import 'package:aezakmi/features/bloc/auth/auth_repository.dart';
import 'package:aezakmi/features/bloc/auth/auth_state.dart';
import 'package:aezakmi/features/home_page.dart';
import 'package:aezakmi/features/registration_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin(BuildContext context, bool isLoading) {
    if (isLoading) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите email и пароль')),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароль должен быть не менее 6 символов')),
      );
      return;
    }

    context.read<AuthBloc>().add(
          LoginRequested(email: email, password: password),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(getIt<AuthRepository>()),
      child: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
          if (state is AuthSuccess) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          return Scaffold(
            body: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(AppAssets.imagesBackground),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: Image.asset(AppAssets.imagesPattern),
                  ),
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Spacer(),
                        Row(
                          children: [
                            Text(
                              'Вход',
                              style: AppTextStyles.bold(
                                color: AppColors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                              ).copyWith(
                                fontFamily: 'PressStart2P',
                                shadows: [
                                  Shadow(
                                    color: AppColors.white,
                                    offset: Offset(0, 0),
                                    blurRadius: 25,
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        AppTextWidget(
                          title: 'e-mail',
                          hint: 'Введите электронную почту',
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),
                        AppTextWidget(
                          title: 'Пароль',
                          hint: 'Введите пароль',
                          controller: _passwordController,
                          obscureText: true,
                        ),
                        Spacer(),
                        AppButton(
                          title: isLoading ? 'Загрузка...' : 'Войти',
                          onTap: () => _submitLogin(context, isLoading),
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          title: 'Регистрация',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const RegistrationPage(),
                              ),
                            );
                          },
                          color: AppColors.white,
                          textColor: AppColors.black,
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}