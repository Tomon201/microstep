import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Main shell tabs (4-tab navigation):
/// - Mobile: `NavigationBar` with 4 destinations (`home`, `courses`, `cards`, `profile`).
/// - Web/Desktop: `NavigationRail` with the same 4 destinations.
enum MainNavTab {
  home, // index 0: «Главная»
  courses, // index 1: «Курсы»
  cards, // index 2: «Карточки»
  profile, // index 3: «Профиль»
}

final class NavigationState extends Equatable {
  const NavigationState({
    this.selectedTab = MainNavTab.home,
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
