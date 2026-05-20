import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thaqafni/logic/auth/login_bloc.dart';
import '../../repositories/login_repo.dart';
import 'ForgotPasswordScreen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // الهوية اللونية الموحدة (الوردي المترب والبيج)
  final Color primaryColor = const Color(0xFFC08261);
  final Color secondaryColor = const Color(0xFFE2C799);
  final Color accentColor = const Color(0xFF9A4444);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showCustomSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state is LoginSuccess) {
            _showCustomSnackBar(context, "أهلاً بكِ في ثقفني", Colors.green.shade600);

            if (state.role == 'Admin') {
              Navigator.pushReplacementNamed(context, '/admin');
            } else if (state.role == 'Doctor') {
              Navigator.pushReplacementNamed(context, '/doctor_home');
            } else {
              if (state.isGuest) {
                Navigator.pushReplacementNamed(context, '/pregnant_home');
              } else {
                if (state.isProfileComplete) {
                  Navigator.pushReplacementNamed(context, '/pregnant_home');
                } else {
                  Navigator.pushReplacementNamed(context, '/CPS');
                }
              }
            }
          }
          if (state is LoginError) {
            bool isNotVerified = state.message.contains("تفعيل حسابك");

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message, textAlign: TextAlign.right),
                backgroundColor: isNotVerified ? Colors.orange.shade800 : Colors.red.shade600,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),


                duration: const Duration(seconds: 4),


                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),

                action: isNotVerified
                    ? SnackBarAction(
                  label: "إعادة إرسال",
                  textColor: Colors.white,
                  onPressed: () async {
                    // الكود الخاص بإعادة الإرسال كما هو
                  },
                )
                    : null,
              ),
            );
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              children: [
                // الهيدر الموحد
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [secondaryColor, primaryColor],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(100)),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              "images/log.png", // اللوغو الأساسي للتطبيق
                              height: 150,
                              width: 150,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(Icons.spa, size: 80, color: primaryColor),
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          "ثـقـفـنـي",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(25.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("تسجيل الدخول",
                            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: primaryColor)),
                        const SizedBox(height: 10),
                        const Text("يسعدنا انضمامك إلينا مرة أخرى", style: TextStyle(color: Colors.grey)),
                        const SizedBox(height: 30),

                        _buildTextField(
                          controller: _emailController,
                          label: "البريد الإلكتروني",
                          icon: Icons.email_outlined,
                          validator: (value) {
                            if (value == null || value.isEmpty) return "يرجى إدخال البريد الإلكتروني";
                            final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                            if (!emailRegex.hasMatch(value)) return "صيغة البريد غير صحيحة";
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        _buildTextField(
                          controller: _passwordController,
                          label: "كلمة المرور",
                          icon: Icons.lock_outline,
                          isPassword: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) return "يرجى إدخال كلمة المرور";
                            if (value.length < 6) return "كلمة المرور يجب أن تكون 6 خانات على الأقل";
                            return null;
                          },
                        ),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ForgotPasswordScreen())),
                            child: Text("نسيت كلمة المرور؟", style: TextStyle(color: accentColor)),
                          ),
                        ),
                        const SizedBox(height: 30),

                        state is LoginLoading
                            ? Center(child: CircularProgressIndicator(color: primaryColor))
                            : ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              context.read<LoginBloc>().add(OnLogin(
                                  email: _emailController.text.trim(),
                                  password: _passwordController.text.trim()
                              ));
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 55),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 5,
                          ),
                          child: const Text("دخول", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),

                        const SizedBox(height: 20),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("ليس لديكِ حساب؟"),
                            TextButton(
                              onPressed: () => Navigator.pushNamed(context, "/signup"),
                              child: Text("إنشاء حساب جديد",
                                  style: TextStyle(fontWeight: FontWeight.bold, color: accentColor)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required IconData icon, bool isPassword = false, String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: primaryColor.withOpacity(0.7)),
        prefixIcon: Icon(icon, color: primaryColor),
        filled: true,
        fillColor: primaryColor.withOpacity(0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: primaryColor, width: 1.5)
        ),
      ),
    );
  }
}