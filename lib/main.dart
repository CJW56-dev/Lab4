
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

  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  void _onLogin(User user) {
    setState(() {
      _user = user;
      _changingStyle = false;
    });
  }

  void _onAestheticSaved(String id) {
    setState(() {
      _user = User(_user!.id, _user!.email, id);
      _changingStyle = false;
    });
  }

  void _logout() {
    setState(() {
      _user = null;
      _changingStyle = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final aesthetic = aestheticById(_user?.aesthetic);

    final accent = aesthetic == null
        ? AppColors.brand
        : Color(aesthetic.color);

    final isDark = _themeMode == ThemeMode.dark;

    Widget screen;

    if (_user == null) {
      screen = AuthScreen(
        onLogin: _onLogin,
        onToggleTheme: _toggleTheme,
      );
    } else if (_user!.aesthetic == null || _changingStyle) {
      screen = AestheticPickerScreen(
        user: _user!,
        onSaved: _onAestheticSaved,
        onCancel: _user!.aesthetic == null
            ? null
            : () {
          setState(() {
            _changingStyle = false;
          });
        },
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

      theme: appTheme(
        accent,
        brightness: Brightness.light,
      ),

      darkTheme: appTheme(
        accent,
        brightness: Brightness.dark,
      ),

      themeMode: _themeMode,

      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (isDark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark)
              .copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor:
            isDark ? AppColors.bg : const Color(0xFFF8F6FA),
            systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
          ),
          child: child!,
        );
      },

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
