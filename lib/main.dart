import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'providers/post_provider.dart';
import 'providers/payment_provider.dart';
import 'services/auth_service.dart';
import 'services/user_service.dart';
import 'services/post_service.dart';
import 'core/network/api_client.dart';
import 'core/network/dio_client.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  final authService = await AuthService.getInstance();
  final userService = await UserService.getInstance();
  final apiClient = await ApiClient.getInstance();
  final postService = PostService(DioClient(apiClient.dio));
  
  runApp(MyApp(
    authService: authService,
    userService: userService,
    postService: postService,
  ));
}

class MyApp extends StatelessWidget {
  final AuthService authService;
  final UserService userService;
  final PostService postService;

  const MyApp({
    Key? key,
    required this.authService,
    required this.userService,
    required this.postService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService),
        ),
        ChangeNotifierProvider(
          create: (_) => UserProvider(userService),
        ),
        ChangeNotifierProvider(
          create: (_) => PostProvider(postService),
        ),
        ChangeNotifierProvider(
          create: (_) => PaymentProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'TikLive',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            switch (authProvider.state) {
              case AuthState.initial:
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              case AuthState.authenticated:
                return const MainScreen();
              case AuthState.unauthenticated:
              case AuthState.error:
              case AuthState.emailVerificationRequired:
                return const LoginScreen();
              case AuthState.loading:
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
            }
          },
        ),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
