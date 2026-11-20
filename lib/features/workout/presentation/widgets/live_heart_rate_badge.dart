import 'package:fitnessapp/app/theme/app_radii.dart';
import 'package:fitnessapp/features/profile/presentation/widgets/connected_devices_modal.dart';
import 'package:fitnessapp/features/profile/services/wearables_service.dart';
import 'package:flutter/material.dart';

class LiveHeartRateBadge extends StatefulWidget {
  const LiveHeartRateBadge({super.key});

  @override
  State<LiveHeartRateBadge> createState() => _LiveHeartRateBadgeState();
}

class _LiveHeartRateBadgeState extends State<LiveHeartRateBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.90, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: WearablesService.isGoogleFitConnectedNotifier,
      builder: (context, isGFit, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: WearablesService.isWearOSConnectedNotifier,
          builder: (context, isWearOS, _) {
            final isConnected = isGFit || isWearOS;

            if (!isConnected) {
              return InkWell(
                onTap: () => ConnectedDevicesModal.show(context),
                borderRadius: BorderRadius.circular(AppRadii.full),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.watch_rounded,
                        size: 13,
                        color: Color(0xFF64748B),
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Watch',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ValueListenableBuilder<int>(
              valueListenable: WearablesService.currentHeartRateNotifier,
              builder: (context, bpm, _) {
                return InkWell(
                  onTap: () => ConnectedDevicesModal.show(context),
                  borderRadius: BorderRadius.circular(AppRadii.full),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(AppRadii.full),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ScaleTransition(
                          scale: _scaleAnimation,
                          child: const Icon(
                            Icons.favorite_rounded,
                            size: 13,
                            color: Color(0xFFEF4444),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          bpm > 0 ? '$bpm BPM' : '-- BPM',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFB91C1C),
                            fontFamily: 'ClashDisplay',
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
