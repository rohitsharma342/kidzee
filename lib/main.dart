import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/app.dart';
import 'controllers/auth_controller.dart';
import 'controllers/comic_controller.dart';
import 'controllers/notification_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => ComicController()),
        ChangeNotifierProvider(create: (_) => NotificationController()),
      ],
      child: const KidzeeApp(),
    ),
  );
}