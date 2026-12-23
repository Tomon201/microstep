import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Main shell tabs (3-tab navigation):
/// - Mobile: Floating pill bottom bar with elevated centered `profile`.
/// - Web/Desktop: `NavigationRail` with the same 3 destinations.
enum MainNavTab {
  courses, // index 0 (Left): «Курсы» (unified dashboard + catalog)
  profile, // index 1 (Center): «Профиль»
  cards, // index 2 (Right): «Карточки»
}

final class NavigationState extends Equatable {
  const NavigationState({
    this.selectedTab = MainNavTab.courses,
    this.isShellNavigationVisible = true,
  });

  final MainNavTab selectedTab;

  /// Hidden inside nested routes (CourseDetail, LessonPlayer, Study, Builders, Auth, Settings, etc.).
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
