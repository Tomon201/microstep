import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:microstep_app/core/config/app_config.dart';
import 'package:microstep_app/core/errors/failures.dart';
import 'package:microstep_app/core/theme/app_theme.dart';
import 'package:microstep_app/features/auth/domain/entities/auth_session_entity.dart';
import 'package:microstep_app/features/auth/domain/entities/user_entity.dart';
import 'package:microstep_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:microstep_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:microstep_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:microstep_app/features/auth/presentation/bloc/auth_event.dart';
import 'package:microstep_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:microstep_app/features/auth/presentation/pages/onboarding_page.dart';
import 'package:microstep_app/features/settings/domain/entities/app_settings_entity.dart';
import 'package:microstep_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:microstep_app/features/settings/domain/usecases/settings_usecases.dart';
import 'package:microstep_app/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:microstep_app/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  group('Stage 2 Design System, Config & l10n', () {
    test('AppConfig uses 90-second timeouts for Render cold start and AI', () {
      expect(AppConfig.connectTimeout, const Duration(seconds: 90));
      expect(AppConfig.receiveTimeout, const Duration(seconds: 90));
      expect(AppConfig.sendTimeout, const Duration(seconds: 90));
    });

    test('AppTheme.darkTheme matches #0E1314 background and #171E20 surface', () {
      expect(
        AppTheme.darkTheme.scaffoldBackgroundColor,
        const Color(0xFF0E1314),
      );
      expect(AppTheme.darkTheme.cardTheme.color, const Color(0xFF171E20));
      expect(
        AppTheme.darkTheme.colorScheme.primary,
        const Color(0xFF14B8A6),
      );
    });

    test('AppLocalizations loads ru, kk, en with MicroStep branding', () async {
      for (final code in ['ru', 'kk', 'en']) {
        final l10n = await AppLocalizations.delegate.load(Locale(code));
        expect(l10n.appTitle, 'MicroStep');
        expect(l10n.authContinueAsGuest, isNotEmpty);
        expect(l10n.onboardingStartButton, isNotEmpty);
      }
    });
  });

  group('Stage 2 Onboarding & Guest Auth', () {
    late _MockSettingsRepository settingsRepo;
    late _MockAuthRepository authRepo;

    setUp(() {
      settingsRepo = _MockSettingsRepository();
      authRepo = _MockAuthRepository();

      when(() => settingsRepo.readLocalSettings()).thenReturn(
        const AppSettingsEntity(
          themeMode: ThemeMode.dark,
          localeCode: 'ru',
          reminderEnabled: true,
          reminderTime: '20:00',
          onboardingCompleted: false,
          offlineDownloadsEnabled: true,
        ),
      );
      when(() => settingsRepo.completeOnboarding()).thenAnswer(
        (_) async => const Success(
          AppSettingsEntity(
            themeMode: ThemeMode.dark,
            localeCode: 'ru',
            reminderEnabled: true,
            reminderTime: '20:00',
            onboardingCompleted: true,
            offlineDownloadsEnabled: true,
          ),
        ),
      );
      when(() => authRepo.onSessionExpired)
          .thenAnswer((_) => const Stream<void>.empty());
    });

    testWidgets(
      'OnboardingPage renders 3 slides, advances, and marks onboarding completed',
      (tester) async {
        final settingsBloc = SettingsBloc(
          repository: settingsRepo,
          updateThemeMode: UpdateThemeModeUseCase(settingsRepo),
          updateLocale: UpdateLocaleUseCase(settingsRepo),
          updateReminderSettings: UpdateReminderSettingsUseCase(settingsRepo),
        );

        await tester.pumpWidget(
          BlocProvider<SettingsBloc>(
            create: (_) => settingsBloc,
            child: MaterialApp(
              locale: const Locale('ru'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              home: const OnboardingPage(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Преврати обучение в привычку'), findsOneWidget);

        await tester.tap(find.text('Далее'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('Карточки и умные термины'), findsOneWidget);

        await tester.tap(find.text('Далее'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('ИИ-ассистент и серия дней'), findsOneWidget);

        await tester.tap(find.text('Начать'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(settingsBloc.state.settings.onboardingCompleted, isTrue);
        verify(() => settingsRepo.completeOnboarding()).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'AuthBloc handles AuthGuestLoginRequested and authenticates guest user',
      build: () {
        final guestUser = UserEntity(
          id: 'g-1',
          username: 'guest_abc123',
          displayName: 'Гость',
          isGuest: true,
          coinsBalance: 100,
          currentStreak: 0,
          longestStreak: 0,
          preferredLang: 'ru',
          reminderEnabled: true,
          reminderTime: '20:00',
          createdAt: DateTime.utc(2026, 12, 12),
        );
        when(() => authRepo.loginAsGuest()).thenAnswer(
          (_) async => Success(
            AuthSessionEntity(
              accessToken: 'acc',
              refreshToken: 'ref',
              user: guestUser,
            ),
          ),
        );
        return AuthBloc(
          repository: authRepo,
          loginUseCase: LoginUseCase(authRepo),
          registerUseCase: RegisterUseCase(authRepo),
          guestLoginUseCase: GuestLoginUseCase(authRepo),
          getCurrentUserUseCase: GetCurrentUserUseCase(authRepo),
          bindEmailUseCase: BindEmailUseCase(authRepo),
          forgotPasswordUseCase: ForgotPasswordUseCase(authRepo),
          resetPasswordUseCase: ResetPasswordUseCase(authRepo),
          logoutUseCase: LogoutUseCase(authRepo),
        );
      },
      act: (bloc) => bloc.add(const AuthGuestLoginRequested()),
      expect: () => [
        const AuthState(status: AuthStatus.loading),
        isA<AuthState>()
            .having((s) => s.status, 'status', AuthStatus.authenticated)
            .having((s) => s.user?.isGuest, 'user.isGuest', true),
      ],
    );
  });
}
