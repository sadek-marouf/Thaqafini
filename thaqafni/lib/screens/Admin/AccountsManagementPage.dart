import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../logic/Admin/admin_bloc.dart';
import '../../models/user_models.dart';

class AccountsManagementPage extends StatelessWidget {
  const AccountsManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("إدارة الحسابات"),
          backgroundColor: Colors.teal,
          bottom: const TabBar(
            tabs: [
              Tab(text: "الأطباء"),
              Tab(text: "الحوامل"),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            UsersList(role: 'Doctor'),
            UsersList(role: 'Pregnant'),
          ],
        ),
      ),
    );
  }
}

class UsersList extends StatefulWidget {
  final String role;

  const UsersList({super.key, required this.role});

  @override
  State<UsersList> createState() => _UsersListState();
}

class _UsersListState extends State<UsersList> {

  @override
  void initState() {
    super.initState();

    final bloc = context.read<AdminBloc>();

    // ⭐️ جلب البيانات المناسبة
    if (widget.role == 'Doctor') {
      bloc.add(FetchDoctorsEvent());
    } else {
      bloc.add(FetchPregnantWomenEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdminBloc, AdminState>(
      builder: (context, state) {

        // 🔄 تحميل
        if (state is AdminLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // 🔥 الحالة الجديدة الموحدة
        if (state is UsersLoaded) {

          final List<UserRegistrationModel> users =
          widget.role == 'Doctor'
              ? state.doctors
              : state.pregnantWomen;

          if (users.isEmpty) {
            return const Center(child: Text("لا توجد حسابات"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: users.length,
            itemBuilder: (_, i) {
              final user = users[i];
              final isActive = user.isActive ?? true;

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.teal.shade100,
                    child: Icon(
                      widget.role == 'Doctor'
                          ? Icons.medical_services
                          : Icons.pregnant_woman,
                      color: Colors.teal,
                    ),
                  ),

                  // ⭐️ العنوان (دائماً ظاهر)
                  title: Text(
                    user.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  subtitle: Text(
                    widget.role == 'Doctor'
                        ? (user.section ?? "طبيب")
                        : "حامل",
                  ),

                  // ⭐️ تفاصيل عند التوسيع
                  children: [

                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          _infoRow(Icons.email, "الإيميل", user.email),
                          _infoRow(Icons.phone, "الهاتف", user.phone),

                          // ⭐️ معلومات إضافية للطبيب فقط
                          if (widget.role == 'Doctor') ...[
                            _infoRow(
                              Icons.school,
                              "الشهادة",
                              user.certificates ?? "غير متوفر",
                            ),
                            _infoRow(
                              Icons.medical_information,
                              "التخصص",
                              user.section ?? "غير محدد",
                            ),
                          ],

                          const SizedBox(height: 10),

                          // ⭐️ أزرار التحكم
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [

                              IconButton(
                                tooltip: user.isActive ?? true
                                    ? "تعطيل الحساب"
                                    : "تفعيل الحساب",
                                icon: Icon(
                                  (user.isActive ?? true)
                                      ? Icons.lock_open
                                      : Icons.lock,
                                  color: (user.isActive ?? true)
                                      ? Colors.green
                                      : Colors.orange,
                                ),
                                onPressed: () {
                                  context.read<AdminBloc>().add(
                                    ToggleUserStatusEvent(
                                      uid: user.uid!,
                                      role: widget.role,
                                      isActive:
                                      !(user.isActive ?? true),
                                    ),
                                  );
                                },
                              ),

                              IconButton(
                                tooltip: "حذف الحساب",
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () =>
                                    _confirmDelete(context, user.uid!),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }

        // ⚠️ في البداية أو حالة غير متوقعة
        return const Center(child: Text("لا توجد بيانات"));
      },
    );
  }
  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.teal),
          const SizedBox(width: 8),
          Text(
            "$label: ",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  // ⭐️ نافذة تأكيد الحذف
  void _confirmDelete(BuildContext context, String uid) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("تأكيد الحذف"),
        content: const Text("هل أنت متأكد من حذف هذا الحساب نهائياً؟"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("إلغاء"),
          ),
          TextButton(
            onPressed: () {
              context.read<AdminBloc>().add(
                DeleteUserEvent(
                  uid: uid,
                  role: widget.role,
                ),
              );
              Navigator.pop(ctx);
            },
            child: const Text(
              "حذف",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}