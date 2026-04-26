import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/posts/post_list_screen.dart';
import 'screens/splash/splash_screen.dart';
import 'utils/app_colors.dart';
import 'screens/posts/post_detail_screen.dart';
import 'screens/applications/apply_screen.dart';
import 'screens/posts/add_post_screen.dart';
import 'screens/applications/applicants_screen.dart';
import 'screens/posts/my_posts_screen.dart';
import 'screens/posts/edit_post_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'services/notification_service.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await NotificationService.instance.init();

  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Squad Up',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        fontFamily: 'Roboto',
      ),
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName: (_) => const SplashScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        PostListScreen.routeName: (_) => const PostListScreen(),
        PostDetailScreen.routeName: (_) => const PostDetailScreen(),
        ApplyScreen.routeName: (_) => const ApplyScreen(),
        AddPostScreen.routeName: (_) => const AddPostScreen(),
        ApplicantsScreen.routeName: (_) => const ApplicantsScreen(),
        MyPostsScreen.routeName: (_) => const MyPostsScreen(),
        EditPostScreen.routeName: (_) => const EditPostScreen(),
ProfileScreen.routeName: (_) => const ProfileScreen(),
      },
    );
  }
}