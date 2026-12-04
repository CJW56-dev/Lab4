
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'aesthetic_screen.dart';
import 'auth_screen.dart';
import 'database.dart';
import 'models.dart';
import 'theme.dart';
import 'wardrobe_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  db = await AppDatabase.open();

  runApp(const StyleApp());
}

class StyleApp extends StatefulWidget {
  const StyleApp({super.key});

  @override
  State<StyleApp> createState() => _StyleAppState();
}

class _StyleAppState extends State<StyleApp> {
  User? _user;
  bool _changingStyle = false;

  // Called after successful login or registration.
  void _onLogin(User u) {
    setState(() {
      _user = u;
      _changingStyle = false;
    });
  }

  // Called after the user saves an aesthetic.
  void _onAestheticSaved(String id) {
    setState(() {
      _user = User(_user!.id, _user!.email, id);
      _changingStyle = false;
    });
  }

  // Return to the login screen.
  void _logout() {
    setState(() {
      _user = null;
      _changingStyle = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final a = aestheticById(_user?.aesthetic);
    final accent = a == null ? AppColors.brand : Color(a.color);

    // Select the screen based on the user's login and aesthetic.
    Widget screen;

    if (_user == null) {
      screen = AuthScreen(
        onLogin: _onLogin,
      );
    } else if (_user!.aesthetic == null || _changingStyle) {
      screen = AestheticPickerScreen(
        user: _user!,
        onSaved: _onAestheticSaved,
        onCancel: _user!.aesthetic == null
            ? null
            : () => setState(() {
          _changingStyle = false;
        }),
        onLogout: _logout,
      );
    } else {
      screen = WardrobeScreen(
        key: ValueKey('${_user!.id}-${_user!.aesthetic}'),
        user: _user!,
        onChangeStyle: () {
          setState(() {
            _changingStyle = true;
          });
        },
        onLogout: _logout,
      );
    }

    return MaterialApp(
      title: 'StyleTS',
      debugShowCheckedModeBanner: false,
      theme: appTheme(accent),

      // Configure Android status and navigation bar appearance.
      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: AppColors.bg,
            systemNavigationBarIconBrightness: Brightness.light,
          ),
          child: child!,
        );
      },

      // Animate transitions between screens.
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: screen,
      ),
    );
  }
}
