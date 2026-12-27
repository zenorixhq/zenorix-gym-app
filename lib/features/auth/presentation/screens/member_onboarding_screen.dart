import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/auth/services/onboarding_service.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MemberOnboardingScreen extends StatefulWidget {
  final VoidCallback? onCompleted;

  const MemberOnboardingScreen({super.key, this.onCompleted});

  @override
  State<MemberOnboardingScreen> createState() => _MemberOnboardingScreenState();
}

class _MemberOnboardingScreenState extends State<MemberOnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const Color _bg = Color(0xFFFFFFFF);
  static const Color _ink = Color(0xFF111111);
  static const Color _muted = Color(0xFF8E8E93);
  static const Color _subInk = Color(0xFF6E6E73);
  static const Color _plum = Color(0xFF111111);
  static const Color _brandPurple = Color(0xFF7C3AED);
  static const Color _pillSelectedBg = Color(0xFFF3E8FF);
  static const Color _pillSelectedBorder = Color(0xFF7C3AED);
  static const Color _pillSelectedInk = Color(0xFF5B21B6);
  static const Color _border = Color(0xFFE5E5EA);

  static const List<String> _goals = [
    'Build muscle',
    'Gain strength',
    'Fat loss',
  ];
  static const List<String> _levels = [
    'Beginner',
    'Intermediate',
    'Advanced',
  ];
  static const List<String> _days = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  static const List<String> _styles = ['Self-directed', 'Trainer-guided'];
  static const List<String> _scanChoices = [
    'Fetch from InBody',
    "No, I haven't",
  ];
  static const List<String> _branches = ['Vyttila', 'MG Road'];

  int _step = 0;
  late bool _emailStepDone;
  bool _checkingEmail = false;
  String? _emailError;
  final TextEditingController _emailCtrl = TextEditingController();
  late OnboardingProfile _profile;
  late final AnimationController _stepAnimController;
  final TextEditingController _weightCtrl = TextEditingController();
  final TextEditingController _heightCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailStepDone = AuthService.isAuthenticated;
    _stepAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 580),
    )..forward();
    _profile = OnboardingService.profileNotifier.value;
    if (_profile.weightKg != null) {
      _weightCtrl.text = _displayMass(_profile.weightKg!);
    }
    if (_profile.heightCm != null) {
      _heightCtrl.text = _displayLength(_profile.heightCm!);
    }
  }

  @override
  void dispose() {
    _stepAnimController.dispose();
    _emailCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitEmailGate() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _emailError = 'Please enter a valid email address.');
      return;
    }
    setState(() {
      _emailError = null;
      _checkingEmail = true;
    });
    final isCoach = await AuthService.checkIsInvitedCoach(email);
    if (!mounted) return;
    setState(() => _checkingEmail = false);
    if (isCoach) {
      context.go(AppRoutes.signup, extra: email);
      return;
    }
    setState(() => _emailStepDone = true);
    _stepAnimController.forward(from: 0);
  }

  void _goToStep(int nextStep) {
    setState(() => _step = nextStep);
    _stepAnimController.forward(from: 0);
  }

  String _displayMass(double kg) {
    final v = _profile.massUnit == 'lb' ? kg * 2.20462262 : kg;
    return v.toStringAsFixed(1);
  }

  String _displayLength(double cm) {
    final v = _profile.lengthUnit == 'in' ? cm / 2.54 : cm;
    return v.toStringAsFixed(1);
  }

  bool get _canProceed {
    if (!_emailStepDone) {
      return _emailCtrl.text.trim().contains('@') && !_checkingEmail;
    }
    switch (_step) {
      case 0:
        return _profile.goal.isNotEmpty && _profile.level.isNotEmpty;
      case 1:
        return _profile.weekDays.isNotEmpty &&
            _profile.trainingStyle.isNotEmpty;
      case 2:
        return _profile.scanChoice.isNotEmpty;
      case 3:
      case 4:
        return true;
      case 5:
        return _profile.branch.isNotEmpty;
      default:
        return false;
    }
  }

  Future<void> _onNext() async {
    if (!_emailStepDone) {
      await _submitEmailGate();
      return;
    }
    if (!_canProceed) return;
    if (_step == 2 && _profile.scanChoice == 'Fetch from InBody') {
      final imported = await _showInbodyImportDialog();
      if (!imported || !mounted) return;
      _goToStep(3);
      return;
    }
    if (_step < 5) {
      await OnboardingService.saveDraft(_profile);
      if (!mounted) return;
      _goToStep(_step + 1);
    } else {
      await OnboardingService.completeOnboarding(_profile);
      if (!mounted) return;
      if (widget.onCompleted != null) {
        widget.onCompleted!();
      } else if (!AuthService.isAuthenticated) {
        final email = _emailCtrl.text.trim();
        context.go(
          AppRoutes.signup,
          extra: email.isNotEmpty ? email : null,
        );
      } else {
        context.go(AppRoutes.home);
      }
    }
  }

  Future<bool> _showInbodyImportDialog() async {
    var cur = InbodyService.current;
    final phoneCtrl = TextEditingController();
    bool isLookingUp = false;
    String? lookupNote;

    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFFFAF9F6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: const Text(
            'Review your InBody scan',
            style: TextStyle(
              fontFamily: 'ClashDisplay',
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter your gym phone number to fetch your pre-signup scan, or use the loaded values.',
                style: TextStyle(fontSize: 13, color: _muted),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: 'e.g. 9876543210',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: isLookingUp
                        ? null
                        : () async {
                            final phone = phoneCtrl.text.trim();
                            if (phone.length < 6) return;
                            setDialogState(() {
                              isLookingUp = true;
                              lookupNote = null;
                            });
                            final found = await InbodyService.claimOrPullForPhone(
                              phone,
                            );
                            if (!ctx.mounted) return;
                            setDialogState(() {
                              isLookingUp = false;
                              if (found != null) {
                                cur = found;
                                lookupNote = 'Scan loaded for $phone';
                              } else {
                                lookupNote = 'No scan found for $phone';
                              }
                            });
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _brandPurple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                    child: Text(isLookingUp ? '...' : 'Look Up'),
                  ),
                ],
              ),
              if (lookupNote != null) ...[
                const SizedBox(height: 6),
                Text(
                  lookupNote!,
                  style: TextStyle(
                    fontSize: 12,
                    color: lookupNote!.startsWith('Scan loaded')
                        ? const Color(0xFF10B981)
                        : _muted,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _scanRow('Weight', '${cur.weight.toStringAsFixed(1)} kg'),
              _scanRow('Body fat', '${cur.bodyFatPercent.toStringAsFixed(1)}%'),
              _scanRow(
                'Skeletal muscle mass',
                '${cur.muscleMass.toStringAsFixed(1)} kg',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: _plum,
                foregroundColor: Colors.white,
              ),
              child: const Text('Use selected values'),
            ),
          ],
        ),
      ),
    );
    phoneCtrl.dispose();
    if (res == true) {
      final heightVal = (cur.extraMetrics['height_cm'] as num?)?.toDouble();
      setState(() {
        _profile = _profile.copyWith(
          weightKg: cur.weight,
          heightCm: heightVal ?? _profile.heightCm,
        );
        _weightCtrl.text = _displayMass(cur.weight);
        if (heightVal != null) {
          _heightCtrl.text = _displayLength(heightVal);
        }
      });
      return true;
    }
    return false;
  }

  Widget _scanRow(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(k, style: const TextStyle(fontSize: 13, color: _muted)),
          Text(
            v,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final h1Size = (screenW * 0.06).clamp(28.0, 36.0);
    final isSolo = !_emailStepDone || _step >= 2;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                // Minimal top bar matching Sign-In / Sign-Up
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () {
                          if (_emailStepDone && _step > 0) {
                            _goToStep(_step - 1);
                          } else if (_emailStepDone && !AuthService.isAuthenticated) {
                            setState(() => _emailStepDone = false);
                          } else if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go(AppRoutes.login);
                          }
                        },
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: _ink,
                          size: 20,
                        ),
                      ),
                      Image.asset(
                        'assets/images/unit45_logo_transparent_dark.png',
                        height: 28,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox(),
                      ),
                      TextButton(
                        onPressed: () => context.go(AppRoutes.login),
                        child: const Text(
                          'Sign in',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _brandPurple,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Vertically & horizontally centered setup area
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isSolo) ...[
                            _staggeredReveal(
                              start: 0.0,
                              end: 0.45,
                              child: Row(
                                children: [
                                  _navSegment('Focus', _step == 0, _step > 0),
                                  const SizedBox(width: 4),
                                  _navSegment('Rhythm', _step == 1, _step > 1),
                                  const SizedBox(width: 4),
                                  _navSegment('Baseline', false, false),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutCubic,
                            switchOutCurve: Curves.easeInCubic,
                            transitionBuilder: (child, anim) =>
                                FadeTransition(
                              opacity: anim,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.04),
                                  end: Offset.zero,
                                ).animate(anim),
                                child: child,
                              ),
                            ),
                            child: KeyedSubtree(
                              key: ValueKey<String>(
                                _emailStepDone ? 'step-$_step' : 'email-gate',
                              ),
                              child: _buildStepBody(h1Size),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Footer matching LoginScreen primary button
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          if (_emailStepDone && _step > 0) ...[
                            TextButton(
                              onPressed: () => _goToStep(_step - 1),
                              style: TextButton.styleFrom(
                                backgroundColor: const Color(0xFFF2F2F7),
                                foregroundColor: _ink,
                                minimumSize: const Size(0, 52),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Back',
                                style: TextStyle(
                                  fontFamily: 'Satoshi',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            child: SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _canProceed ? _onNext : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _plum,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor:
                                      const Color(0xFFE5E5EA),
                                  disabledForegroundColor:
                                      const Color(0xFF8E8E93),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: _checkingEmail
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        !_emailStepDone
                                            ? 'Continue'
                                            : (_step == 5
                                                ? 'Finish setup'
                                                : 'Next'),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: 'Satoshi',
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (!_emailStepDone) ...[
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Already have an account? ',
                              style: TextStyle(
                                fontFamily: 'Satoshi',
                                fontSize: 14,
                                color: _muted,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => context.go(AppRoutes.login),
                              child: const Text(
                                'Sign in',
                                style: TextStyle(
                                  fontFamily: 'Satoshi',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _brandPurple,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _staggeredReveal({
    required double start,
    required double end,
    required Widget child,
  }) {
    final anim = CurvedAnimation(
      parent: _stepAnimController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
  }

  Widget _navSegment(String label, bool current, bool past) {
    final baseColor = past
        ? const Color(0xFFB693C8)
        : const Color(0xFFDFDBE0);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 3,
              width: double.infinity,
              color: baseColor,
              child: current
                  ? AnimatedBuilder(
                      animation: _stepAnimController,
                      builder: (context, _) {
                        final fill = CurvedAnimation(
                          parent: _stepAnimController,
                          curve: const Interval(
                            0.0,
                            0.55,
                            curve: Curves.easeOutCubic,
                          ),
                        ).value;
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: fill.clamp(0.0, 1.0),
                            child: Container(
                              height: 3,
                              color: const Color(0xFF77469B),
                            ),
                          ),
                        );
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 240),
            style: TextStyle(
              fontSize: 12,
              fontFamily: 'Satoshi',
              fontWeight: current ? FontWeight.w700 : FontWeight.w500,
              color: current ? const Color(0xFF59267B) : const Color(0xFF706A72),
            ),
            child: Text(label),
          ),
        ],
      ),
    );
  }

  Widget _buildStepBody(double h1Size) {
    if (!_emailStepDone) {
      return Column(
        children: [
          _staggeredReveal(
            start: 0.0,
            end: 0.48,
            child: _heading(
              'Create account',
              'Enter your email to get started with Unit 45.',
              h1Size,
            ),
          ),
          const SizedBox(height: 16),
          _staggeredReveal(
            start: 0.25,
            end: 0.78,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _border),
                  ),
                  child: TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() => _emailError = null),
                    onSubmitted: (_) => _submitEmailGate(),
                    style: const TextStyle(
                      fontFamily: 'Satoshi',
                      fontSize: 16,
                      color: _ink,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Email',
                      hintStyle: TextStyle(
                        fontFamily: 'Satoshi',
                        fontSize: 16,
                        color: _muted,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
                if (_emailError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _emailError!,
                    style: const TextStyle(
                      fontFamily: 'Satoshi',
                      fontSize: 13,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
                if (_checkingEmail) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Checking account type…',
                    style: TextStyle(
                      fontFamily: 'Satoshi',
                      fontSize: 13,
                      color: _muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }
    switch (_step) {
      case 0:
        return Column(
          children: [
            _staggeredReveal(
              start: 0.0,
              end: 0.48,
              child: _heading(
                'Find your focus',
                'Start with what you want to work on.',
                h1Size,
              ),
            ),
            _staggeredReveal(
              start: 0.28,
              end: 0.78,
              child: _pillGroup(
                'Training goal',
                _goals,
                _profile.goal,
                (v) => setState(() => _profile = _profile.copyWith(goal: v)),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.12),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: _profile.goal.isEmpty
                    ? const SizedBox.shrink(key: ValueKey('no-goal'))
                    : Padding(
                        key: const ValueKey('has-goal'),
                        padding: const EdgeInsets.only(top: 22),
                        child: _pillGroup(
                          'Training experience',
                          _levels,
                          _profile.level,
                          (v) => setState(
                            () => _profile = _profile.copyWith(level: v),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        );
      case 1:
        return Column(
          children: [
            _staggeredReveal(
              start: 0.0,
              end: 0.45,
              child: _heading(
                'Shape your week',
                'Choose the days you usually have time to train.',
                h1Size,
              ),
            ),
            _staggeredReveal(
              start: 0.22,
              end: 0.68,
              child: Column(
                children: [
                  const Text(
                    'Training days',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'ClashDisplay',
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 9),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Row(
                      children: _days.map((d) {
                        final selected = _profile.weekDays.contains(d);
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: InkWell(
                              onTap: () {
                                final next =
                                    List<String>.from(_profile.weekDays);
                                if (selected) {
                                  next.remove(d);
                                } else {
                                  next.add(d);
                                }
                                setState(
                                  () => _profile =
                                      _profile.copyWith(weekDays: next),
                                );
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                curve: Curves.easeOutCubic,
                                constraints: const BoxConstraints(minHeight: 44),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 7),
                                decoration: BoxDecoration(
                                  color:
                                      selected ? _pillSelectedBg : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color:
                                        selected ? _pillSelectedBorder : _border,
                                  ),
                                  boxShadow: selected
                                      ? const [
                                          BoxShadow(
                                            color: Color(0x1655226F),
                                            blurRadius: 8,
                                            offset: Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    d,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontFamily: 'Satoshi',
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color:
                                          selected ? _pillSelectedInk : _ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            _staggeredReveal(
              start: 0.42,
              end: 0.92,
              child: _pillGroup(
                'How will you train?',
                _styles,
                _profile.trainingStyle,
                (v) => setState(
                  () => _profile = _profile.copyWith(trainingStyle: v),
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: _profile.trainingStyle.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      key: ValueKey(_profile.trainingStyle),
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _profile.trainingStyle == 'Trainer-guided'
                            ? 'Follow the sessions your Unit45 trainer assigns.'
                            : 'Build and log routines from your workout library.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          fontFamily: 'Satoshi',
                          color: _muted,
                        ),
                      ),
                    ),
            ),
          ],
        );
      case 2:
        return Column(
          children: [
            _staggeredReveal(
              start: 0.0,
              end: 0.48,
              child: _heading('Already tested at Unit45?', null, h1Size),
            ),
            _staggeredReveal(
              start: 0.28,
              end: 0.88,
              child: _pillGroup(
                '',
                _scanChoices,
                _profile.scanChoice,
                (v) => setState(
                  () => _profile = _profile.copyWith(scanChoice: v),
                ),
              ),
            ),
          ],
        );
      case 3:
        return Column(
          children: [
            _heading('Choose your units', null, h1Size),
            _pillGroup(
              'Weight',
              const ['kg', 'lb'],
              _profile.massUnit,
              (v) => setState(() => _profile = _profile.copyWith(massUnit: v)),
            ),
            const SizedBox(height: 12),
            _pillGroup(
              'Height',
              const ['cm', 'in'],
              _profile.lengthUnit,
              (v) => setState(
                () => _profile = _profile.copyWith(lengthUnit: v),
              ),
            ),
            const SizedBox(height: 12),
            _pillGroup(
              'Distance',
              const ['km', 'mi'],
              _profile.distanceUnit,
              (v) => setState(
                () => _profile = _profile.copyWith(distanceUnit: v),
              ),
            ),
          ],
        );
      case 4:
        return Column(
          children: [
            _heading('Your measurements', null, h1Size),
            Container(
              padding: const EdgeInsets.fromLTRB(17, 15, 17, 15),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE3DDE2)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _weightCtrl,
                          textAlign: TextAlign.center,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Weight (${_profile.massUnit})',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (val) {
                            final n = double.tryParse(val);
                            if (n != null) {
                              final kg = _profile.massUnit == 'lb'
                                  ? n / 2.20462262
                                  : n;
                              _profile = _profile.copyWith(weightKg: kg);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _heightCtrl,
                          textAlign: TextAlign.center,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Height (${_profile.lengthUnit})',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (val) {
                            final n = double.tryParse(val);
                            if (n != null) {
                              final cm =
                                  _profile.lengthUnit == 'in' ? n * 2.54 : n;
                              _profile = _profile.copyWith(heightCm: cm);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _profile.gender.isEmpty
                        ? 'Unspecified'
                        : _profile.gender,
                    decoration: InputDecoration(
                      labelText: 'Gender',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: const [
                      'Unspecified',
                      'Male',
                      'Female',
                      'Other',
                      'Prefer not to say',
                    ]
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _profile = _profile.copyWith(
                          gender: (v == null || v == 'Unspecified') ? '' : v,
                        );
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE3DDE2)),
              ),
              child: CheckboxListTile(
                value: _profile.healthConnectLater,
                onChanged: (v) => setState(
                  () => _profile =
                      _profile.copyWith(healthConnectLater: v == true),
                ),
                activeColor: const Color(0xFF673282),
                title: const Text(
                  'Set up Health Connect later',
                  style: TextStyle(fontSize: 14, fontFamily: 'Satoshi'),
                ),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
          ],
        );
      default:
        return Column(
          children: [
            _heading('Choose your training branch', null, h1Size),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: DropdownButtonFormField<String>(
                initialValue:
                    _profile.branch.isEmpty ? null : _profile.branch,
                hint: const Text('Choose your branch'),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: _border),
                  ),
                ),
                items: _branches
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(
                      () => _profile = _profile.copyWith(branch: v),
                    );
                  }
                },
              ),
            ),
          ],
        );
    }
  }

  Widget _heading(String title, String? sub, double h1Size) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: h1Size,
            fontWeight: FontWeight.w600,
            fontFamily: 'ClashDisplay',
            color: _ink,
            letterSpacing: -1.7,
            height: 1.1,
          ),
        ),
        if (sub != null) ...[
          const SizedBox(height: 10),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontFamily: 'Satoshi',
              fontWeight: FontWeight.w500,
              color: _subInk,
            ),
          ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _pillGroup(
    String label,
    List<String> options,
    String current,
    ValueChanged<String> onSelect,
  ) {
    return Column(
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: 'ClashDisplay',
              color: _ink,
            ),
          ),
          const SizedBox(height: 9),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: options.map((opt) {
            final selected = current == opt;
            return InkWell(
              onTap: () => onSelect(opt),
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                constraints: const BoxConstraints(minHeight: 44),
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? _pillSelectedBg : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? _pillSelectedBorder : _border,
                  ),
                  boxShadow: selected
                      ? const [
                          BoxShadow(
                            color: Color(0x1655226F),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  opt,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Satoshi',
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? _pillSelectedInk : _ink,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
