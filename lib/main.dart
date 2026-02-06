import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_provider.dart';
import 'screens/home/home_screen.dart';
import 'screens/reader/reader_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'models/epub_book.dart';
import 'constants/app_constants.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AppProvider(),
      child: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          final isNightMode = appProvider.userPreferences.nightMode;

          return MaterialApp(
            title: AppConstants.appName,
            theme: ThemeData(
              primarySwatch: Colors.blue,
              brightness: Brightness.light,
              fontFamily: AppConstants.defaultFont,
            ),
            darkTheme: ThemeData(
              primarySwatch: Colors.blue,
              brightness: Brightness.dark,
              fontFamily: AppConstants.defaultFont,
            ),
            themeMode: isNightMode ? ThemeMode.dark : ThemeMode.light,
            initialRoute: '/',
            routes: {
              '/': (context) => HomeScreen(),
              '/reader': (context) {
                final book = ModalRoute.of(context)?.settings.arguments as EpubBook;
                return ReaderScreen(book: book);
              },
              '/settings': (context) => SettingsScreen(),
            },
          );
        },
      ),
    );
  }
}
