import 'package:financetracker/bloc/auth/auth_bloc.dart';
import 'package:financetracker/bloc/transaction/transaction_bloc.dart';
import 'package:financetracker/views/login.dart';
import 'package:financetracker/views/splashscreen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  runApp(MultiBlocProvider(
      providers: [
      BlocProvider<AuthBloc>(create: (BuildContext context) => AuthBloc()),
      BlocProvider<TransactionBloc>(create: (BuildContext context) => TransactionBloc()..add(LoadTransactions())),
      ],
      child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Finova',
      theme: ThemeData(

        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  @override
  Widget build(BuildContext context) {

    return Scaffold();
  }
}
