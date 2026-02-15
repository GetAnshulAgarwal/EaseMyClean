import 'package:flutter/material.dart';
import 'package:mycleaningservice/providers/auth_provider.dart';
import 'package:mycleaningservice/providers/form_provider.dart';
import 'package:mycleaningservice/providers/ticket_provider.dart';
import 'package:mycleaningservice/screens/splash_screen.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyCleaningServices());
}

class MyCleaningServices extends StatelessWidget {
  const MyCleaningServices({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TicketProvider()),
        ChangeNotifierProvider(create: (_) => FormProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'mycleaningservices',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const SplashScreen(),
      ),
    );
  }
}
