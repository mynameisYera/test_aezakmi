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
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submitRegister(BuildContext context, bool isLoading) {
    if (isLoading) {
      return;
    }

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заполните все поля')),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароль должен быть не менее 6 символов')),
      );
      return;
    }

    if (password != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пароли не совпадают')),
      );
      return;
    }

    context.read<AuthBloc>().add(
          RegisterRequested(
            name: name,
            email: email,
            password: password,
          ),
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
                  SafeArea(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: IntrinsicHeight(
                              child: Column(
                                children: [
                                  const SizedBox(height: 24),
                                  Row(
                                    children: [
                                      Text(
                                        'Регистрация',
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
                                    title: 'Имя',
                                    hint: 'Введите ваше имя',
                                    controller: _nameController,
                                  ),
                                  const SizedBox(height: 16),
                                  AppTextWidget(
                                    title: 'e-mail',
                                    hint: 'Введите электронную почту',
                                    controller: _emailController,
                                    keyboardType: TextInputType.emailAddress,
                                  ),
                                  const SizedBox(height: 8),
                                  Divider(
                                    color: AppColors.inputBorder,
                                  ),
                                  const SizedBox(height: 8),
                                  AppTextWidget(
                                    title: 'Пароль',
                                    hint: '8-16 символов',
                                    controller: _passwordController,
                                    obscureText: true,
                                  ),
                                  const SizedBox(height: 16),
                                  AppTextWidget(
                                    title: 'Подтверждение пароля',
                                    hint: '8-16 символов',
                                    controller: _confirmController,
                                    obscureText: true,
                                  ),
                                  const Spacer(),
                                  AppButton(
                                    title: isLoading
                                        ? 'Загрузка...'
                                        : 'Зарегистрироваться',
                                    onTap: () =>
                                        _submitRegister(context, isLoading),
                                    color: AppColors.white,
                                    textColor: AppColors.black,
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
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