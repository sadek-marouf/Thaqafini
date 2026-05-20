import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:thaqafni/logic/Admin/admin_bloc.dart';
import 'package:thaqafni/logic/Admin/dietary_plan_bloc.dart';
import 'package:thaqafni/logic/Admin/exercise_bloc.dart';
import 'package:thaqafni/logic/Admin/pregnancy_bloc.dart';
import 'package:thaqafni/logic/user/advice_bloc.dart';

import 'package:thaqafni/logic/user/consultation_bloc.dart';

import 'package:thaqafni/logic/user/health_bloc.dart';
import 'package:thaqafni/repositories/BabyRepository.dart';

import 'package:thaqafni/repositories/DietaryPlan_repo.dart';
import 'package:thaqafni/repositories/Exercise_repo.dart';
import 'package:thaqafni/repositories/Pregnancydata_repo.dart';
import 'package:thaqafni/repositories/admin_repo.dart';
import 'package:thaqafni/repositories/advic_repo.dart';
import 'package:thaqafni/repositories/care_repo.dart';
import 'package:thaqafni/repositories/consultation_repo.dart';
import 'package:thaqafni/repositories/health_repo.dart';
import 'package:thaqafni/repositories/login_repo.dart';
import 'package:thaqafni/repositories/registr_repo.dart';
import 'package:thaqafni/screens/Admin/AccountsManagementPage.dart';
import 'package:thaqafni/screens/Admin/AdminMainScreen.dart';


import 'package:thaqafni/screens/auth/Login.dart';
import 'package:thaqafni/screens/auth/Register.dart';

import 'package:thaqafni/screens/doctor/DoctorMainScreen.dart';

import 'package:thaqafni/screens/user/CompleteProfileScreen.dart';
import 'package:thaqafni/screens/user/PregnantHomeScreen.dart';
import 'package:workmanager/workmanager.dart';

import 'controller/ExactAlarmHelper.dart';

import 'controller/NotificationService.dart';
import 'logic/Admin/advic_bloc.dart';
import 'logic/auth/login_bloc.dart';
import 'logic/auth/register_bloc.dart';
import 'logic/user/baby_bloc.dart';
import 'logic/user/growth_bloc.dart';
import 'logic/user/vaccine_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (e) {
    print("Firebase Error: $e");
  }
  try {
    await ExactAlarmHelper.checkAndRequest();
    await NotificationService.initLocalNotifications();
    Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: true,
    );
  }catch(e){print("NotificationService Error : $e") ; }



  //await FoodDataSeeder.seedFirst20Foods();
  // await DietaryPlans.uploadDietaryPlans() ;
  //await ExerciseUploader.uploadSuggestedExercises() ;
  // await message.getMyDeviceToken() ;
  //await advise.seedMotivationalAdvices() ;
  //await PregnancyStagesData.uploadPregnancyStages() ;

  runApp(const ThaqafniApp());
}

class ThaqafniApp extends StatelessWidget {
  const ThaqafniApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => RegistrationRepository()),
        RepositoryProvider(create: (context) => LoginRepository()),
        RepositoryProvider(create: (context) => HealthRepository()),
        RepositoryProvider(create: (context) => CareRepository()),
        RepositoryProvider(create: (context) => ConsultationRepository()),

        RepositoryProvider(create: (context) => AdminRepository()),
        RepositoryProvider(create: (context) => DietaryPlanRepository()),
        RepositoryProvider(create: (context) => ExerciseRepository()) ,
        RepositoryProvider(create: (context) => AdvicRepository()) ,
        RepositoryProvider(create: (context) => PregnancyRepository()) ,
        RepositoryProvider(create: (context) => PregnancyRepository()) ,
        RepositoryProvider(create: (context) => BabyRepository()),
        RepositoryProvider(create: (context) => AdminRepository()),

      ],

      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                RegisterBloc(context.read<RegistrationRepository>()),
          ),
          BlocProvider(
            create: (context) => LoginBloc(context.read<LoginRepository>()),
          ),
          BlocProvider(
            create: (context) => HealthBloc(context.read<HealthRepository>()),
          ),
          BlocProvider(
            create: (context) => AdviceBloc(context.read<CareRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                ConsultationBloc(context.read<ConsultationRepository>()),
          ),
          BlocProvider(
            create: (context) => BabyBloc(context.read<BabyRepository>()),
          ),
          BlocProvider(
            create: (context) => GrowthBloc(context.read<BabyRepository>()),
          ),
          BlocProvider(
            create: (context) => VaccineBloc(context.read<BabyRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                AdminBloc(adminRepository: context.read<AdminRepository>()),
          ),
          BlocProvider(
            create: (context) => DietaryPlanBloc(
              repository: context.read<DietaryPlanRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => ExerciseBloc(
                context.read<ExerciseRepository>()
            ),
          ),
          BlocProvider(
            create: (context) => AdvicBloc(
                context.read<AdvicRepository>()
            ),
          ),
          BlocProvider(
            create: (context) => PregnancyBloc(
                context.read<PregnancyRepository>()
            ),
          )
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          routes: {
            '/login': (context) => const LoginScreen(),
            '/signup': (context) => const SignUpScreen(),
            '/pregnant_home': (context) => PregnantHomeScreen(),
            '/CPS': (context) => CompleteProfileScreen(),
            '/doctor_home': (context) => DoctorMainScreen(),
            '/admin' : (context) => AdminMainScreen()

          },

          locale: const Locale('ar', 'SA'),
          supportedLocales: const [Locale('ar', 'SA')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          theme: ThemeData(
            fontFamily: 'Cairo',
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFE91E63),
              primary: const Color(0xFFE91E63),
            ),
            useMaterial3: true,
          ),

          home: const LoginScreen(),
        ),
      ),
    );
  }
}
