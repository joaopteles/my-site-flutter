import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'theme/app_theme.dart';

class MySiteApp extends StatelessWidget {
  const MySiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'João Pedro Teles',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const HomePage(),
    );
  }
}
