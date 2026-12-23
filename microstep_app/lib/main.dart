import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injection_container.dart';
import 'core/navigation/main_shell_page.dart';
import 'core/navigation/navigation_cubit.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/adaptive_scaffold.dart';
import 'core/widgets/app_motion.dart';
import 'core/widgets/state_views.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/pages/auth_page.dart';
import 'features/auth/presentation/pages/onboarding_page.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/settings/presentation/bloc/settings_event.dart';
import 'features/settings/presentation/bloc/settings_state.dart';
import 'features/sync_and_media/presentation/bloc/offline_sync_bloc.dart';
import 'features/sync_and_media/presentation/bloc/offline_sync_event.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const MicrostepApp());
}

/// Root application bootstrap wiring global BLoCs, Light/Dark `ThemeData`,
/// `AppLocalizations` (`l10n`), and Auth -> Adaptive MainShell routing.
class MicrostepApp extends StatelessWidget {
  const MicrostepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsBloc>(
          create: (_) => sl<SettingsBloc>(),
        ),
        BlocProvider<AuthBloc>(
          create: (_) => sl<AuthBloc>()..add(const AuthCheckRequested()),
        ),
        BlocProvider<NavigationCubit>(
          create: (_) => sl<NavigationCubit>(),
        ),
        BlocProvider<OfflineSyncBloc>(
          create: (_) =>
              sl<OfflineSyncBloc>()..add(const OfflineSyncMonitoringStarted()),
        ),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (prev, curr) =>
            curr.isAuthenticated &&
            (!prev.isAuthenticated || prev.user?.id != curr.user?.id),
        listener: (context, _) {
          context.read<SettingsBloc>().add(const SettingsStarted());
        },
        child: BlocBuilder<SettingsBloc, SettingsState>(
          buildWhen: (prev, curr) =>
              prev.settings.themeMode != curr.settings.themeMode ||
              prev.settings.localeCode != curr.settings.localeCode ||
              prev.settings.onboardingCompleted !=
                  curr.settings.onboardingCompleted,
          builder: (context, settingsState) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              onGenerateTitle: (ctx) => AppLocalizations.of(ctx).appTitle,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: settingsState.settings.themeMode,
              themeAnimationDuration: (View.maybeOf(context)
                          ?.platformDispatcher
                          .accessibilityFeatures
                          .disableAnimations ??
                      false)
                  ? Duration.zero
                  : AppMotion.standard,
              themeAnimationCurve: AppMotion.curve,
              locale: settingsState.settings.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, authState) {
                  final Widget root;
                  if (authState.status == AuthStatus.initial) {
                    root = const Scaffold(
                      key: ValueKey<String>('root_loading'),
                      body: SafeArea(
                        child: AdaptiveContentContainer(
                          maxWidth: 480,
                          child: SkeletonListView(itemCount: 3),
                        ),
                      ),
                    );
                  } else if (authState.isAuthenticated ||
                      (authState.user != null &&
                          (authState.status == AuthStatus.loading ||
                              authState.status == AuthStatus.error))) {
                    root = MainShellPage(
                      key: ValueKey<String>('root_shell_${authState.user!.id}'),
                    );
                  } else if (!settingsState.settings.onboardingCompleted) {
                    root = const OnboardingPage(
                      key: ValueKey<String>('root_onboarding'),
                    );
                  } else {
                    root = const AuthPage(
                      key: ValueKey<String>('root_auth'),
                    );
                  }
                  return AppAnimatedSwitch(
                    duration: AppMotion.pageTransition,
                    alignment: Alignment.topCenter,
                    child: root,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
