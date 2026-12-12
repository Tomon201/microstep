import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Main shell tabs per Plan v9 section 2:
/// - Mobile: `BottomNavigationBar` with 3 tabs and `profile` visually highlighted in the CENTER.
/// - Web/Desktop: `NavigationRail` with the same 3 destinations.
enum MainNavTab {
  courses, // index 0 (Left): «Главная (Курсы)»
  profile, // index 1 (Center): «Профиль»
  folders, // index 2 (Right): «Папки (Слова)»
}

final class NavigationState extends Equatable {
  const NavigationState({
    this.selectedTab = MainNavTab.courses,
    this.isShellNavigationVisible = true,
  });

  final MainNavTab selectedTab;

  /// Hidden inside Lesson player, Quizlet study modes, Course/Module creation, and Auth.
  final bool isShellNavigationVisible;

  int get selectedIndex => selectedTab.index;

  NavigationState copyWith({
    MainNavTab? selectedTab,
    bool? isShellNavigationVisible,
  }) {
    return NavigationState(
      selectedTab: selectedTab ?? this.selectedTab,
      isShellNavigationVisible:
          isShellNavigationVisible ?? this.isShellNavigationVisible,
    );
  }

  @override
  List<Object?> get props => [selectedTab, isShellNavigationVisible];
}

class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit() : super(const NavigationState());

  void selectTab(MainNavTab tab) {
    emit(state.copyWith(selectedTab: tab, isShellNavigationVisible: true));
  }

  void selectIndex(int index) {
    if (index < 0 || index >= MainNavTab.values.length) return;
    selectTab(MainNavTab.values[index]);
  }

  void setShellNavigationVisible(bool visible) {
    if (state.isShellNavigationVisible == visible) return;
    emit(state.copyWith(isShellNavigationVisible: visible));
  }
}
