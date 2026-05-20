import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thaqafni/logic/auth/register_bloc.dart';
import '../../models/user_models.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _certController = TextEditingController();
  final TextEditingController _sectionController = TextEditingController();

  String selectedRole = 'Pregnant';

  // --- ألوان الحامل (الوردي المترب) ---
  final Color pregnantPrimary = const Color(0xFFC08261);
  final Color pregnantSecondary = const Color(0xFFE2C799);

  // --- ألوان الطبيب (الكحلي الطبي المعتمد) ---
  final Color doctorPrimary = const Color(0xFF2C3E50); // كحلي غامق رسمي
  final Color doctorSecondary = const Color(0xFF5D6D7E); // رمادي مزرق هادئ

  // دالة لجلب اللون النشط بناءً على الدور المختار
  Color get _activeColor => selectedRole == 'Doctor' ? doctorPrimary : pregnantPrimary;
  Color get _activeSecondary => selectedRole == 'Doctor' ? doctorSecondary : pregnantSecondary;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _certController.dispose();
    _sectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<RegisterBloc, RegisterState>(
        listener: (context, state) {
          if (state is RegisterSuccess) {
            _showCustomSnackBar(
                context,
                "تم إنشاء الحساب! يرجى تفعيل حسابك عبر الرابط المرسل لبريدك الإلكتروني",
                Colors.blue.shade600
            );

            // التوجيه لشاشة تسجيل الدخول بدلاً من الصفحة الرئيسية
            // لكي لا يدخل إلا بعد التفعيل
            Navigator.pushReplacementNamed(context, '/login');
          } else if (state is RegisterError) {
            _showCustomSnackBar(context, state.message, Colors.red.shade600);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            child: Column(
              children: [
                // الهيدر يتغير لونه ديناميكياً
                // الهيدر العلوي بتنسيق الصورة الجديد والديناميكي
                AnimatedContainer(
                  duration: const Duration(milliseconds: 500),
                  height: 250,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_activeSecondary, _activeColor],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(80)),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 40),

                        // الحاوية الدائرية الجديدة للوغو مع تنسيق احترافي
                        Container(
                          width:140, // مقاس موحد واحترافي
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white, // خلفية بيضاء لبروز اللوغو
                            border: Border.all(color: Colors.white, width: 3), // إطار أبيض
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 4), // ظل ناعم لأسفل
                              ),
                            ],
                            // وضع الصورة داخل الديكور لضمان الـ Fit الصحيح
                            image: DecorationImage(
                              image: AssetImage(
                                selectedRole == 'Doctor'
                                    ? "images/re.png" // لوغو الطبيب
                                    : "images/ree.png", // لوغو الحامل
                              ),
                              fit: BoxFit.cover, // يضمن ملء الدائرة دون تشويه
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),
                        const Text(
                          "إنشاء حساب جديد",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5, // تحسين تنسيق الخط
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCustomField(_nameController, "الاسم الكامل", Icons.person_outline),
                      const SizedBox(height: 15),
                      _buildCustomField(_emailController, "البريد الإلكتروني", Icons.email_outlined, keyboardType: TextInputType.emailAddress),
                      const SizedBox(height: 15),
                      _buildCustomField(_phoneController, "رقم الهاتف", Icons.phone_android_outlined, keyboardType: TextInputType.phone),
                      const SizedBox(height: 15),
                      _buildCustomField(_passwordController, "كلمة المرور", Icons.lock_outline, isPassword: true),

                      const SizedBox(height: 25),
                      Text("التسجيل كـ:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _activeColor)),
                      const SizedBox(height: 15),

                      Row(
                        children: [
                          _buildRoleButton("حامل", 'Pregnant', Icons.woman),
                          const SizedBox(width: 15),
                          _buildRoleButton("طبيب", 'Doctor', Icons.medical_information_outlined),
                        ],
                      ),

                      if (selectedRole == 'Doctor') ...[
                        const SizedBox(height: 20),
                        const Divider(),
                        const SizedBox(height: 10),
                        _buildCustomField(_certController, "الشهادات العلمية", Icons.card_membership_outlined),
                        const SizedBox(height: 15),
                        _buildCustomField(_sectionController, "التخصص / القسم", Icons.account_tree_outlined),
                      ],

                      const SizedBox(height: 40),

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: state is RegisterLoading
                            ? Center(child: CircularProgressIndicator(color: _activeColor))
                            : ElevatedButton(
                          onPressed: () {
                            if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
                              _showCustomSnackBar(context, "يرجى ملء كافة الحقول", Colors.orange.shade800);
                              return;
                            }
                            final user = UserRegistrationModel(
                              name: _nameController.text.trim(),
                              email: _emailController.text.trim(),
                              phone: _phoneController.text.trim(),
                              role: selectedRole,
                              isActive: selectedRole == 'Doctor' ? false : true,
                            );
                            context.read<RegisterBloc>().add(OnRegister(user: user, password: _passwordController.text));
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _activeColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 4,
                          ),
                          child: const Text("إنشاء الحساب", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("لديك حساب بالفعل؟"),
                          TextButton(
                            onPressed: () => Navigator.pushNamed(context, "/login"),
                            child: Text("سجل الدخول الآن", style: TextStyle(fontWeight: FontWeight.bold, color: _activeColor)),
                          ),
                        ],
                      ),
                      // داخل Column في الـ Padding الخاص بالواجهة، أسفل زر ElevatedButton الأصلي:

                      const SizedBox(height: 15), // مسافة بسيطة

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: () {
                            // التحقق فقط من الإيميل والباسورد لأن الضيف يريد الدخول بسرعة
                            if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
                              _showCustomSnackBar(context, "يرجى إدخال البريد وكلمة المرور للمتابعة كضيف", Colors.orange.shade800);
                              return;
                            }

                            // إنشاء موديل الضيف (باعتباره حامل وببيانات افتراضية للبقية)
                            final guestUser = UserRegistrationModel(
                              name: _nameController.text.isEmpty ? "زائرة (ضيف)" : _nameController.text.trim(),
                              email: _emailController.text.trim(),
                              phone: _phoneController.text.isEmpty ? "0000000000" : _phoneController.text.trim(),
                              role: 'Pregnant', // الضيف دائماً حامل بناءً على طلبك
                              isActive: true,
                            );

                            // إرسال حدث تسجيل الضيف الجديد
                            context.read<RegisterBloc>().add(
                                OnGuestRegister(user: guestUser, password: _passwordController.text)
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: _activeColor, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          child: Text(
                            "المتابعة كضيف (تصفح سريع)",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _activeColor
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showCustomSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      ),
    );
  }

  Widget _buildCustomField(TextEditingController controller, String label, IconData icon, {bool isPassword = false, TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _activeColor.withOpacity(0.7)),
        prefixIcon: Icon(icon, color: _activeColor),
        filled: true,
        fillColor: _activeColor.withOpacity(0.05),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: _activeColor, width: 1.5)),
      ),
    );
  }

  Widget _buildRoleButton(String title, String value, IconData icon) {
    bool isSelected = selectedRole == value;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => selectedRole = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? _activeColor : Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: _activeColor, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isSelected ? Colors.white : _activeColor),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: isSelected ? Colors.white : _activeColor, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }
}