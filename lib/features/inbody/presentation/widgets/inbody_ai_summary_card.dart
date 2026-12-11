import 'dart:async';

import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/inbody/models/inbody_ai_summary.dart';
import 'package:fitnessapp/features/inbody/models/inbody_record.dart';
import 'package:fitnessapp/features/inbody/services/inbody_ai_service.dart';
import 'package:fitnessapp/features/inbody/services/inbody_service.dart';
import 'package:flutter/material.dart';

class InBodyAiSummaryCard extends StatefulWidget {
  final InBodyRecord? recordOverride;
  final InBodyRecord? previousOverride;

  const InBodyAiSummaryCard({
    super.key,
    this.recordOverride,
    this.previousOverride,
  });

  @override
  State<InBodyAiSummaryCard> createState() => _InBodyAiSummaryCardState();
}

class _InBodyAiSummaryCardState extends State<InBodyAiSummaryCard> {
  InBodyAiSummary? _summary;
  bool _hasRequested = false;
  bool _isLoading = false;
  String? _lastKey;

  Timer? _typingTimer;
  int _typedChars = 0;
  bool _showDetails = false;

  @override
  void dispose() {
    _typingTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant InBodyAiSummaryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recordOverride?.createdAt != widget.recordOverride?.createdAt ||
        oldWidget.previousOverride?.createdAt !=
            widget.previousOverride?.createdAt) {
      _resetToPrompt();
    }
  }

  void _resetToPrompt() {
    _typingTimer?.cancel();
    setState(() {
      _hasRequested = false;
      _isLoading = false;
      _summary = null;
      _typedChars = 0;
      _showDetails = false;
      _lastKey = null;
    });
  }

  Future<void> _runAnalysis({bool forceRefresh = false}) async {
    _typingTimer?.cancel();
    final history = InbodyService.scanHistoryNotifier.value;
    final current =
        widget.recordOverride ?? InbodyService.latestRecordNotifier.value;
    final previous =
        widget.previousOverride ?? (history.length > 1 ? history[1] : null);
    _lastKey =
        '${current.createdAt.toIso8601String()}_${current.weight}_${current.bodyFatPercent}';

    setState(() {
      _hasRequested = true;
      _isLoading = true;
      _typedChars = 0;
      _showDetails = false;
    });

    final result = await InBodyAiService.summarizeReport(
      current: current,
      previous: previous,
      forceRefresh: forceRefresh,
    );
    if (!mounted) return;

    setState(() {
      _summary = result;
      _isLoading = false;
    });

    _startTypewriter(result.headline);
  }

  void _startTypewriter(String headline) {
    _typingTimer?.cancel();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion || headline.isEmpty) {
      setState(() {
        _typedChars = headline.length;
        _showDetails = true;
      });
      return;
    }

    _typingTimer = Timer.periodic(const Duration(milliseconds: 18), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_typedChars >= headline.length) {
        timer.cancel();
        setState(() => _showDetails = true);
        return;
      }
      setState(() {
        _typedChars = (_typedChars + 1).clamp(0, headline.length);
      });
    });
  }

  Color _badgeColor(String label) {
    switch (label) {
      case 'Goal Zone':
      case 'Recomp Progress':
        return const Color(0xFF10B981);
      case 'Needs Focus':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF7C3AED);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.recordOverride != null) {
      return _buildCard(context);
    }
    return ValueListenableBuilder<InBodyRecord>(
      valueListenable: InbodyService.latestRecordNotifier,
      builder: (context, record, _) {
        final key =
            '${record.createdAt.toIso8601String()}_${record.weight}_${record.bodyFatPercent}';
        if (_lastKey != null && _lastKey != key && !_isLoading) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _resetToPrompt();
          });
        }
        return _buildCard(context);
      },
    );
  }

  Widget _buildCard(BuildContext context) {
    final summary = _summary;
    final badgeColor = summary != null
        ? _badgeColor(summary.overallScoreLabel)
        : const Color(0xFF7C3AED);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: Color(0xFF7C3AED),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Unit 45 AI Coach Summary',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'ClashDisplay',
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      !_hasRequested
                          ? 'On-demand scan breakdown'
                          : (summary?.isAiGenerated == true
                              ? 'Powered by Gemini AI'
                              : 'Smart Composition Analyzer'),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              if (summary != null && !_isLoading)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                  ),
                  child: Text(
                    summary.overallScoreLabel,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
              if (_hasRequested) ...[
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Regenerate Summary',
                  onPressed:
                      _isLoading ? null : () => _runAnalysis(forceRefresh: true),
                  icon: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF7C3AED),
                          ),
                        )
                      : const Icon(
                          Icons.refresh_rounded,
                          size: 18,
                          color: Color(0xFF7C3AED),
                        ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (!_hasRequested) ...[
            const Text(
              'Tap below to analyze your body composition, compare trends, and get personalized next steps.',
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _runAnalysis(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF000000),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.auto_awesome_rounded, size: 17),
                label: const Text(
                  'Analyze with AI',
                  style: TextStyle(
                    fontFamily: 'ClashDisplay',
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ),
          ] else if (_isLoading) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF7C3AED),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Analyzing composition & trends...',
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
          ] else if (summary != null) ...[
            Text(
              summary.headline.substring(
                0,
                _typedChars.clamp(0, summary.headline.length),
              ),
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: AppColors.textPrimary,
              ),
            ),
            AnimatedOpacity(
              opacity: _showDetails ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOut,
              child: _showDetails
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (summary.strengths.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.md),
                          _buildBulletGroup(
                            title: 'STRENGTHS',
                            items: summary.strengths,
                            dotColor: const Color(0xFF10B981),
                          ),
                        ],
                        if (summary.focusAreas.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          _buildBulletGroup(
                            title: 'FOCUS AREAS',
                            items: summary.focusAreas,
                            dotColor: const Color(0xFFF59E0B),
                          ),
                        ],
                        if (summary.actionPlan.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          _buildBulletGroup(
                            title: 'NEXT STEPS',
                            items: summary.actionPlan,
                            dotColor: const Color(0xFF7C3AED),
                            numbered: true,
                          ),
                        ],
                        const SizedBox(height: 10),
                        const Text(
                          'AI-generated coaching insights • Not medical advice',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBulletGroup({
    required String title,
    required List<String> items,
    required Color dotColor,
    bool numbered = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: dotColor,
          ),
        ),
        const SizedBox(height: 4),
        ...items.asMap().entries.map((entry) {
          final idx = entry.key;
          final text = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: numbered
                      ? Text(
                          '${idx + 1}.',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: dotColor,
                          ),
                        )
                      : Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: Color(0xFF334155),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
