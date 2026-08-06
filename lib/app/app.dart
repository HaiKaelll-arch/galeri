import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/storage/local_storage_manager.dart';
import '../core/theme/app_theme.dart';
import '../features/media/data/datasources/media_local_datasource.dart';
import '../features/media/data/repositories/media_repository_impl.dart';
import '../features/media/presentation/bloc/media_bloc.dart';
import '../features/media/presentation/bloc/media_event.dart';
import '../features/media/presentation/pages/main_navigation_screen.dart';

/// App: Entry point utama widget MaterialApp dengan Dynamic Color support
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final localDataSource = MediaLocalDataSourceImpl();
    final localStorageManager = LocalStorageManagerImpl();
    final repository = MediaRepositoryImpl(
      localDataSource: localDataSource,
      localStorageManager: localStorageManager,
    );

    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        return BlocProvider(
          create: (context) =>
              MediaBloc(repository: repository)..add(LoadMediaItemsEvent()),
          child: MaterialApp(
            title: 'Galeri Media Premium',
            debugShowCheckedModeBanner: false,
            themeMode: ThemeMode.system,
            theme: AppTheme.lightTheme(lightDynamic),
            darkTheme: AppTheme.darkTheme(darkDynamic),
            home: const MainNavigationScreen(),
          ),
        );
      },
    );
  }
}
