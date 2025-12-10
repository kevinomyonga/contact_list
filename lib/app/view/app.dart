import 'package:contact_list/bloc/bloc.dart';
import 'package:contact_list/l10n/l10n.dart';
import 'package:contact_list/routing/routing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Use BlocProvider to create and provide the ContactCubit instance.
    // The Cubit will be initialized (and load contacts) as soon as the app 
    // starts.
    return BlocProvider(
      create: (context) => ContactCubit(),
      child: MaterialApp.router(
        theme: ThemeData(
          appBarTheme: AppBarTheme(
            backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          ),
          useMaterial3: true,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }
}
