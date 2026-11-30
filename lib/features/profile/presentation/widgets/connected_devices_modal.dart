import 'package:fitnessapp/app/theme/app_colors.dart';
import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/app/theme/app_spacing.dart';
import 'package:fitnessapp/features/profile/services/wearables_service.dart';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class ConnectedDevicesModal extends StatelessWidget {
  const ConnectedDevicesModal({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ConnectedDevicesModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xxl)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5E8FF),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                  ),
                  child: const HugeIcon(
                    icon: HugeIcons.strokeRoundedSmartWatch03,
                    color: Color(0xFF9132DB),
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Connected Devices',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          fontFamily: 'ClashDisplay',
                        ),
                      ),
                      Text(
                        'Sync Google Fit, smartwatches & health sensors',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.divider),

          // Body Content
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Live Synced Telemetry Card (Visible when any device is connected)
                  ValueListenableBuilder<bool>(
                    valueListenable: WearablesService.isGoogleFitConnectedNotifier,
                    builder: (context, isGfit, _) {
                      return ValueListenableBuilder<bool>(
                        valueListenable: WearablesService.isWearOSConnectedNotifier,
                        builder: (context, isWearOS, _) {
                          final hasAny = isGfit || isWearOS;
                          if (!hasAny) return const SizedBox.shrink();

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildLiveTelemetryCard(context),
                              const SizedBox(height: AppSpacing.xl),
                            ],
                          );
                        },
                      );
                    },
                  ),

                  const Text(
                    'AVAILABLE PLATFORMS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textMuted,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 1. Google Fit Card
                  ValueListenableBuilder<bool>(
                    valueListenable:
                        WearablesService.isGoogleFitConnectedNotifier,
                    builder: (context, isConnected, _) {
                      return _buildDeviceCard(
                        title: 'Google Fit',
                        subtitle: isConnected
                            ? (WearablesService.isHealthConnectSupported
                                ? 'Auto-sync active via Health Connect'
                                : 'Google Fit Active • Tap Calibrate to sync steps')
                            : (WearablesService.isHealthConnectSupported
                                ? 'Auto-sync steps, calories & HR via Health Connect'
                                : 'Sync daily steps, active energy & fitness data'),
                        iconData: Icons.favorite_rounded,
                        iconColor: const Color(0xFFEA4335), // Google Red
                        iconBg: const Color(0xFFFEE2E2),
                        badgeText: isConnected ? 'Connected' : 'Not Connected',
                        badgeColor: isConnected
                            ? const Color(0xFF10B981)
                            : const Color(0xFF94A3B8),
                        isConnected: isConnected,
                        onToggle: () async {
                          if (isConnected) {
                            await WearablesService.disconnectGoogleFit();
                          } else if (WearablesService.isHealthConnectSupported) {
                            final ok = await WearablesService.connectGoogleFit();
                            if (!context.mounted) return;
                            if (ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Google Fit / Health Connect connected! Real-time sync enabled.',
                                  ),
                                  backgroundColor: Color(0xFF10B981),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text(
                                    'Health Connect permission needed. You can also enter metrics manually.',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                  action: SnackBarAction(
                                    label: 'Manual',
                                    onPressed: () => _showCalibrationDialog(context),
                                  ),
                                ),
                              );
                            }
                          } else {
                            _showCalibrationDialog(context);
                          }
                        },
                      );
                    },
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // 2. Wear OS & Pixel Watch Card
                  ValueListenableBuilder<bool>(
                    valueListenable: WearablesService.isWearOSConnectedNotifier,
                    builder: (context, isConnected, _) {
                      return _buildDeviceCard(
                        title: 'Wear OS & Pixel Watch',
                        subtitle: isConnected
                            ? 'Wear OS Paired • Sensor telemetry active'
                            : 'Real-time heart rate monitoring during workouts',
                        iconData: Icons.watch_rounded,
                        iconColor: const Color(0xFF7C3AED),
                        iconBg: const Color(0xFFF3E8FF),
                        badgeText: isConnected ? 'Connected' : 'Not Connected',
                        badgeColor: isConnected
                            ? const Color(0xFF7C3AED)
                            : const Color(0xFF94A3B8),
                        isConnected: isConnected,
                        onToggle: () async {
                          if (isConnected) {
                            await WearablesService.disconnectWearOS();
                          } else {
                            await WearablesService.connectWearOS();
                          }
                        },
                      );
                    },
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // 3. Samsung Galaxy Watch Card
                  ValueListenableBuilder<bool>(
                    valueListenable:
                        WearablesService.isSamsungHealthConnectedNotifier,
                    builder: (context, isConnected, _) {
                      return _buildDeviceCard(
                        title: 'Samsung Galaxy Watch',
                        subtitle: isConnected
                            ? 'Samsung Health Active • Telemetry bridge enabled'
                            : 'Samsung Health sensor bridge',
                        iconData: Icons.fitness_center_rounded,
                        iconColor: const Color(0xFF0284C7),
                        iconBg: const Color(0xFFE0F2FE),
                        badgeText: isConnected ? 'Connected' : 'Not Connected',
                        badgeColor: isConnected
                            ? const Color(0xFF0284C7)
                            : const Color(0xFF94A3B8),
                        isConnected: isConnected,
                        onToggle: () async {
                          if (isConnected) {
                            await WearablesService.disconnectSamsungHealth();
                          } else {
                            await WearablesService.connectSamsungHealth();
                          }
                        },
                      );
                    },
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // Privacy Note
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.security_rounded,
                          size: 18,
                          color: Color(0xFF64748B),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Your health data is encrypted end-to-end on your device via Android Health Connect. Unit 45 Gym never shares or sells your biometrics.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF64748B),
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveTelemetryCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF9333EA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadii.xl),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.sync_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text(
                'LIVE SENSOR TELEMETRY',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white70,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () => _showCalibrationDialog(context),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.tune_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Calibrate',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  ValueListenableBuilder<bool>(
                    valueListenable: WearablesService.isSyncingNotifier,
                    builder: (context, isSyncing, _) {
                      return InkWell(
                        onTap: isSyncing
                            ? null
                            : () => WearablesService.syncNow(),
                        borderRadius: BorderRadius.circular(AppRadii.full),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(AppRadii.full),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isSyncing)
                                const SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.refresh_rounded,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              const SizedBox(width: 4),
                              Text(
                                isSyncing ? 'Syncing...' : 'Sync Now',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.sync_rounded, size: 14, color: Colors.white70),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  'Connected Source: ${WearablesService.primaryConnectedDeviceName}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // Metrics Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Steps
              ValueListenableBuilder<int>(
                valueListenable: WearablesService.syncedStepsNotifier,
                builder: (context, steps, _) {
                  return _buildTelemetryItem(
                    label: "Today's Steps",
                    value: '$steps',
                    unit: 'steps',
                    icon: Icons.directions_walk_rounded,
                  );
                },
              ),

              // Active Burned Calories
              ValueListenableBuilder<int>(
                valueListenable: WearablesService.syncedActiveCaloriesNotifier,
                builder: (context, cal, _) {
                  return _buildTelemetryItem(
                    label: 'Active Burned',
                    value: '$cal',
                    unit: 'kcal',
                    icon: Icons.local_fire_department_rounded,
                  );
                },
              ),

              // Heart Rate
              ValueListenableBuilder<int>(
                valueListenable: WearablesService.currentHeartRateNotifier,
                builder: (context, bpm, _) {
                  return _buildTelemetryItem(
                    label: 'Live Heart Rate',
                    value: bpm > 0 ? '$bpm' : '--',
                    unit: 'BPM',
                    icon: Icons.favorite_rounded,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryItem({
    required String label,
    required String value,
    required String unit,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: Colors.white70),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white70,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                fontFamily: 'ClashDisplay',
              ),
            ),
            const SizedBox(width: 3),
            Text(
              unit,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDeviceCard({
    required String title,
    required String subtitle,
    required IconData iconData,
    required Color iconColor,
    required Color iconBg,
    required String badgeText,
    required Color badgeColor,
    required bool isConnected,
    required VoidCallback onToggle,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(
          color: isConnected ? const Color(0xFF10B981) : AppColors.divider,
          width: isConnected ? 1.5 : 1.0,
        ),
        boxShadow: isConnected
            ? [
                BoxShadow(
                  color: const Color(0xFF10B981).withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(iconData, color: iconColor, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: badgeColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(AppRadii.full),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: isConnected
                    ? const Color(0xFFDCFCE7)
                    : const Color(0xFF7C3AED),
                borderRadius: BorderRadius.circular(AppRadii.full),
              ),
              child: Text(
                isConnected ? 'Connected' : 'Connect',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isConnected
                      ? const Color(0xFF15803D)
                      : Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCalibrationDialog(BuildContext context) {
    final currentSteps = WearablesService.syncedStepsNotifier.value;
    final currentCal = WearablesService.syncedActiveCaloriesNotifier.value;
    final stepsCtrl = TextEditingController(
      text: currentSteps > 0 ? '$currentSteps' : '',
    );
    final calCtrl = TextEditingController(
      text: currentCal > 0 ? '$currentCal' : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
        title: const Row(
          children: [
            Icon(Icons.tune_rounded, color: Color(0xFF7C3AED), size: 22),
            SizedBox(width: 8),
            Text(
              'Sync Google Fit Data',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                fontFamily: 'ClashDisplay',
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'View your actual activity in the Google Fit app and record today\'s steps and active calories for your Unit 45 dashboard.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.md),
            // Open Google Fit App launcher
            InkWell(
              onTap: () async {
                final opened = await WearablesService.openGoogleFitApp();
                if (!opened && ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(
                      content: Text('Could not open Google Fit app or Play Store.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              borderRadius: BorderRadius.circular(AppRadii.md),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.open_in_new_rounded, size: 16, color: Color(0xFF2563EB)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Open Google Fit App ↗',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: stepsCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Today's Steps",
                hintText: 'e.g. 5000',
                prefixIcon: const Icon(Icons.directions_walk_rounded, color: Color(0xFF7C3AED)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: calCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Active Burned (kcal)',
                hintText: 'e.g. 350',
                prefixIcon: const Icon(Icons.local_fire_department_rounded, color: Color(0xFFEA580C)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final parsedSteps = int.tryParse(stepsCtrl.text.trim()) ?? 0;
              final parsedCal = int.tryParse(calCtrl.text.trim());
              if (!WearablesService.isGoogleFitConnectedNotifier.value) {
                await WearablesService.connectGoogleFit(
                  initialSteps: parsedSteps,
                  initialCal: parsedCal,
                );
              } else {
                await WearablesService.calibrateTelemetry(
                  steps: parsedSteps,
                  activeCalories: parsedCal,
                );
              }
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(parsedSteps > 0
                        ? 'Updated Google Fit data to $parsedSteps steps!'
                        : 'Google Fit connected!'),
                    backgroundColor: const Color(0xFF10B981),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF7C3AED),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.full)),
            ),
            child: const Text('Save & Apply'),
          ),
        ],
      ),
    );
  }
}
