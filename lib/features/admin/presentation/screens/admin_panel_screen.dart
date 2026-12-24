import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_finance_tab.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_home_tab.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_manage_tab.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_members_tab.dart';
import 'package:fitnessapp/features/admin/presentation/widgets/admin_ui_components.dart';
import 'package:fitnessapp/features/admin/services/admin_service.dart';
import 'package:fitnessapp/features/community/services/community_service.dart';
import 'package:fitnessapp/features/trainer/services/gym_classes_service.dart';
import 'package:fitnessapp/shared/widgets/community_floating_button.dart';
import 'package:fitnessapp/shared/widgets/native_tab_transition.dart';
import 'package:fitnessapp/shared/widgets/unit45_loading_screen.dart';
import 'package:flutter/material.dart';

class AdminPanelScreen extends StatefulWidget {
  final int initialTab;
  final String? initialManageSection;

  const AdminPanelScreen({
    super.key,
    this.initialTab = 0,
    this.initialManageSection,
  });

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  int _currentTab = 0;
  final List<int> _tabHistory = [];
  String _memberFilter = 'All';
  String? _manageSection;
  bool _isInSubPage = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
    _manageSection = widget.initialManageSection;
    _isInSubPage = _currentTab == 3 && _manageSection != null;
    _initializeAdminData();
  }

  Future<void> _initializeAdminData() async {
    final sw = Stopwatch()..start();
    try {
      await AdminService.initialize();
      await Future.wait([
        AdminService.syncFromSupabase(),
        CommunityService.initialize(),
        GymClassesService.initialize(),
      ]).timeout(const Duration(seconds: 6));
    } catch (_) {}
    final elapsed = sw.elapsedMilliseconds;
    if (elapsed < 1000) {
      await Future.delayed(Duration(milliseconds: 1000 - elapsed));
    }
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToTab(
    int tabIndex, {
    String? memberFilter,
    String? manageSection,
  }) {
    if (tabIndex != _currentTab) {
      _tabHistory.add(_currentTab);
    }
    setState(() {
      _currentTab = tabIndex;
      if (memberFilter != null) _memberFilter = memberFilter;
      _manageSection = manageSection;
      _isInSubPage = tabIndex == 3 && manageSection != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isInSubPage && _tabHistory.isEmpty && _currentTab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_isInSubPage || _manageSection != null) {
          setState(() {
            _manageSection = null;
            _isInSubPage = false;
          });
        } else if (_tabHistory.isNotEmpty) {
          setState(() {
            _currentTab = _tabHistory.removeLast();
            _manageSection = null;
            _isInSubPage = false;
          });
        } else if (_currentTab != 0) {
          setState(() {
            _currentTab = 0;
            _manageSection = null;
            _isInSubPage = false;
          });
        }
      },
      child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 450),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeOut,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: child,
      ),
      child: _isLoading
          ? const Scaffold(
              key: ValueKey('admin-loading'),
              backgroundColor: Color(0xFF090A0B),
              body: Unit45LoadingWidget(),
            )
          : Scaffold(
              key: const ValueKey('admin-content'),
              backgroundColor: AdminTheme.bg,
              body: SafeArea(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        NativeTabSwitcher(
                          tabIndex: _currentTab,
                          child: _buildCurrentTab(),
                        ),
                        if (_currentTab == 0)
                          const Positioned(
                            right: AppSpacing.xl,
                            bottom: 94,
                            child: SafeArea(
                              minimum: EdgeInsets.only(bottom: 6),
                              child: CommunityFloatingButton(),
                            ),
                          ),
                        if (!_isInSubPage)
                          Positioned(
                            left: AppSpacing.xl,
                            right: AppSpacing.xl,
                            bottom: 0,
                            child: AdminFloatingDock(
                              currentTab: _currentTab,
                              onSelectTab: (idx) {
                                setState(() {
                                  _currentTab = idx;
                                  _isInSubPage = false;
                                  if (idx == 3) {
                                    _manageSection = null;
                                  }
                                });
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildCurrentTab() {
    switch (_currentTab) {
      case 0:
        return AdminHomeTab(onNavigate: _navigateToTab);
      case 1:
        return AdminMembersTab(
          initialFilter: _memberFilter,
          onSubPageChanged: (inSub) {
            if (_isInSubPage != inSub) {
              setState(() => _isInSubPage = inSub);
            }
          },
        );
      case 2:
        return const AdminFinanceTab();
      case 3:
        return AdminManageTab(
          initialSection: _manageSection,
          onBackToHome: () => _navigateToTab(0),
          onSubPageChanged: (inSub) {
            if (_isInSubPage != inSub) {
              setState(() => _isInSubPage = inSub);
            }
          },
        );
      default:
        return AdminHomeTab(onNavigate: _navigateToTab);
    }
  }
}
