import 'package:flutter/material.dart';

import 'providers/user_provider.dart';
import 'screens/user_list_screen.dart';

void main() {
  runApp(const UserListingApp());
}

class UserListingApp extends StatefulWidget {
  const UserListingApp({super.key});

  @override
  State<UserListingApp> createState() => _UserListingAppState();
}

class _UserListingAppState extends State<UserListingApp> {
  late final UserProvider _userProvider;

  @override
  void initState() {
    super.initState();
    _userProvider = UserProvider();
  }

  @override
  void dispose() {
    _userProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'User Listing App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: UserListScreen(provider: _userProvider),
    );
  }
}
