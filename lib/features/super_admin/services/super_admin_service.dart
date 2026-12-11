import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PromoBanner {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String ctaUrl;
  final String targetBranch;
  final bool active;

  const PromoBanner({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.imageUrl = '',
    this.ctaUrl = '',
    this.targetBranch = 'All',
    this.active = true,
  });

  factory PromoBanner.fromJson(Map<String, dynamic> json) => PromoBanner(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        subtitle: json['subtitle']?.toString() ?? '',
        imageUrl: json['image_url']?.toString() ?? '',
        ctaUrl: json['cta_url']?.toString() ?? '',
        targetBranch: json['target_branch']?.toString() ?? 'All',
        active: json['active'] != false,
      );

  PromoBanner copyWith({bool? active}) => PromoBanner(
        id: id,
        title: title,
        subtitle: subtitle,
        imageUrl: imageUrl,
        ctaUrl: ctaUrl,
        targetBranch: targetBranch,
        active: active ?? this.active,
      );
}

class PromoNotification {
  final String id;
  final String title;
  final String body;
  final String targetBranch;
  final DateTime createdAt;

  const PromoNotification({
    required this.id,
    required this.title,
    this.body = '',
    this.targetBranch = 'All',
    required this.createdAt,
  });

  factory PromoNotification.fromJson(Map<String, dynamic> json) =>
      PromoNotification(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        body: json['body']?.toString() ?? '',
        targetBranch: json['target_branch']?.toString() ?? 'All',
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
      );
}

class SupportTicket {
  final String id;
  final String userEmail;
  final String subject;
  final String message;
  final String status;
  final String adminReply;
  final DateTime createdAt;

  const SupportTicket({
    required this.id,
    this.userEmail = '',
    required this.subject,
    required this.message,
    this.status = 'open',
    this.adminReply = '',
    required this.createdAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) => SupportTicket(
        id: json['id']?.toString() ?? '',
        userEmail: json['user_email']?.toString() ?? '',
        subject: json['subject']?.toString() ?? '',
        message: json['message']?.toString() ?? '',
        status: json['status']?.toString() ?? 'open',
        adminReply: json['admin_reply']?.toString() ?? '',
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
      );

  SupportTicket copyWith({String? status, String? adminReply}) => SupportTicket(
        id: id,
        userEmail: userEmail,
        subject: subject,
        message: message,
        status: status ?? this.status,
        adminReply: adminReply ?? this.adminReply,
        createdAt: createdAt,
      );
}

class AppErrorLog {
  final String id;
  final String screen;
  final String errorMessage;
  final String stackTrace;
  final String platform;
  final bool resolved;
  final DateTime createdAt;

  const AppErrorLog({
    required this.id,
    this.screen = '',
    required this.errorMessage,
    this.stackTrace = '',
    this.platform = '',
    this.resolved = false,
    required this.createdAt,
  });

  factory AppErrorLog.fromJson(Map<String, dynamic> json) => AppErrorLog(
        id: json['id']?.toString() ?? '',
        screen: json['screen']?.toString() ?? '',
        errorMessage: json['error_message']?.toString() ?? '',
        stackTrace: json['stack_trace']?.toString() ?? '',
        platform: json['platform']?.toString() ?? '',
        resolved: json['resolved'] == true,
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
            DateTime.now(),
      );

  AppErrorLog copyWith({bool? resolved}) => AppErrorLog(
        id: id,
        screen: screen,
        errorMessage: errorMessage,
        stackTrace: stackTrace,
        platform: platform,
        resolved: resolved ?? this.resolved,
        createdAt: createdAt,
      );
}

class SuperAdminService {
  static final ValueNotifier<bool> maintenanceModeNotifier =
      ValueNotifier<bool>(false);
  static final ValueNotifier<String> maintenanceMessageNotifier =
      ValueNotifier<String>(
    'Unit 45 is undergoing scheduled maintenance. Back shortly!',
  );
  static final ValueNotifier<String> minAppVersionNotifier =
      ValueNotifier<String>('1.0.0');
  static final ValueNotifier<Map<String, bool>> featureFlagsNotifier =
      ValueNotifier<Map<String, bool>>({
    'inbody': true,
    'community': true,
    'payments': true,
    'ai_coach': true,
  });

  static final ValueNotifier<List<PromoBanner>> bannersNotifier =
      ValueNotifier<List<PromoBanner>>([]);
  static final ValueNotifier<List<PromoNotification>> notificationsNotifier =
      ValueNotifier<List<PromoNotification>>([]);
  static final ValueNotifier<List<SupportTicket>> ticketsNotifier =
      ValueNotifier<List<SupportTicket>>([]);
  static final ValueNotifier<List<AppErrorLog>> errorLogsNotifier =
      ValueNotifier<List<AppErrorLog>>([]);
  static final ValueNotifier<List<Map<String, dynamic>>> usersNotifier =
      ValueNotifier<List<Map<String, dynamic>>>([]);

  static SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static Future<void> initialize() async {
    final client = _client;
    if (client == null) return;
    try {
      final configs = await client.from('app_config').select('*');
      for (final row in configs) {
        final key = row['key']?.toString();
        final val = row['value'] is Map
            ? Map<String, dynamic>.from(row['value'] as Map)
            : <String, dynamic>{};
        if (key == 'maintenance_mode') {
          maintenanceModeNotifier.value = val['enabled'] == true;
          maintenanceMessageNotifier.value =
              val['message']?.toString() ?? maintenanceMessageNotifier.value;
        } else if (key == 'min_app_version') {
          minAppVersionNotifier.value = val['version']?.toString() ?? '1.0.0';
        } else if (key == 'feature_flags') {
          featureFlagsNotifier.value = val.map(
            (k, v) => MapEntry(k, v == true),
          );
        }
      }

      final bannerRows = await client
          .from('promo_banners')
          .select('*')
          .order('created_at', ascending: false);
      bannersNotifier.value = bannerRows
          .map((r) => PromoBanner.fromJson(Map<String, dynamic>.from(r)))
          .toList();

      final notifRows = await client
          .from('promo_notifications')
          .select('*')
          .order('created_at', ascending: false)
          .limit(30);
      notificationsNotifier.value = notifRows
          .map((r) => PromoNotification.fromJson(Map<String, dynamic>.from(r)))
          .toList();
    } catch (e) {
      debugPrint('SuperAdminService.initialize notice: $e');
    }
  }

  static Future<void> loadAdminDashboard() async {
    await initialize();
    final client = _client;
    if (client == null) return;
    try {
      final ticketRows = await client
          .from('support_tickets')
          .select('*')
          .order('created_at', ascending: false)
          .limit(100);
      ticketsNotifier.value = ticketRows
          .map((r) => SupportTicket.fromJson(Map<String, dynamic>.from(r)))
          .toList();

      final errRows = await client
          .from('app_error_logs')
          .select('*')
          .order('created_at', ascending: false)
          .limit(100);
      errorLogsNotifier.value = errRows
          .map((r) => AppErrorLog.fromJson(Map<String, dynamic>.from(r)))
          .toList();

      final profileRows =
          await client.from('profiles').select('*').limit(1000);
      usersNotifier.value =
          profileRows.map((r) => Map<String, dynamic>.from(r)).toList();
    } catch (e) {
      debugPrint('SuperAdminService.loadAdminDashboard notice: $e');
    }
  }

  static Future<void> setMaintenanceMode({
    required bool enabled,
    String? message,
  }) async {
    maintenanceModeNotifier.value = enabled;
    if (message != null && message.trim().isNotEmpty) {
      maintenanceMessageNotifier.value = message.trim();
    }
    final client = _client;
    if (client != null) {
      try {
        await client.from('app_config').upsert({
          'key': 'maintenance_mode',
          'value': {
            'enabled': enabled,
            'message': maintenanceMessageNotifier.value,
          },
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        });
      } catch (e) {
        debugPrint('SuperAdminService.setMaintenanceMode notice: $e');
      }
    }
  }

  static Future<void> setFeatureFlag(String key, bool enabled) async {
    final next = Map<String, bool>.from(featureFlagsNotifier.value);
    next[key] = enabled;
    featureFlagsNotifier.value = next;
    final client = _client;
    if (client != null) {
      try {
        await client.from('app_config').upsert({
          'key': 'feature_flags',
          'value': next,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        });
      } catch (e) {
        debugPrint('SuperAdminService.setFeatureFlag notice: $e');
      }
    }
  }

  static Future<void> createBanner({
    required String title,
    String subtitle = '',
    String imageUrl = '',
    String ctaUrl = '',
    String targetBranch = 'All',
  }) async {
    final banner = PromoBanner(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      subtitle: subtitle.trim(),
      imageUrl: imageUrl.trim(),
      ctaUrl: ctaUrl.trim(),
      targetBranch: targetBranch,
      active: true,
    );
    bannersNotifier.value = [banner, ...bannersNotifier.value];

    final client = _client;
    if (client != null) {
      try {
        final inserted = await client
            .from('promo_banners')
            .insert({
              'title': banner.title,
              'subtitle': banner.subtitle,
              'image_url': banner.imageUrl,
              'cta_url': banner.ctaUrl,
              'target_branch': banner.targetBranch,
              'active': true,
            })
            .select()
            .single();
        bannersNotifier.value = [
          PromoBanner.fromJson(Map<String, dynamic>.from(inserted)),
          ...bannersNotifier.value.where((b) => b.id != banner.id),
        ];
      } catch (e) {
        debugPrint('SuperAdminService.createBanner notice: $e');
      }
    }
  }

  static Future<void> toggleBanner(String id, bool active) async {
    bannersNotifier.value = bannersNotifier.value
        .map((b) => b.id == id ? b.copyWith(active: active) : b)
        .toList();
    final client = _client;
    if (client != null && !id.startsWith('local_')) {
      try {
        await client
            .from('promo_banners')
            .update({'active': active}).eq('id', id);
      } catch (_) {}
    }
  }

  static Future<void> sendPromoNotification({
    required String title,
    required String body,
    String targetBranch = 'All',
  }) async {
    final notif = PromoNotification(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      body: body.trim(),
      targetBranch: targetBranch,
      createdAt: DateTime.now(),
    );
    notificationsNotifier.value = [notif, ...notificationsNotifier.value];

    final client = _client;
    if (client != null) {
      try {
        await client.from('promo_notifications').insert({
          'title': notif.title,
          'body': notif.body,
          'target_branch': notif.targetBranch,
        });
      } catch (e) {
        debugPrint('SuperAdminService.sendPromoNotification notice: $e');
      }
    }
  }

  static Future<void> submitSupportTicket({
    required String subject,
    required String message,
    String userEmail = '',
  }) async {
    final ticket = SupportTicket(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      userEmail: userEmail,
      subject: subject.trim(),
      message: message.trim(),
      createdAt: DateTime.now(),
    );
    ticketsNotifier.value = [ticket, ...ticketsNotifier.value];

    final client = _client;
    if (client != null) {
      try {
        await client.from('support_tickets').insert({
          'user_id': client.auth.currentUser?.id,
          'user_email': userEmail.isNotEmpty
              ? userEmail
              : (client.auth.currentUser?.email ?? ''),
          'subject': ticket.subject,
          'message': ticket.message,
        });
      } catch (e) {
        debugPrint('SuperAdminService.submitSupportTicket notice: $e');
      }
    }
  }

  static Future<void> resolveTicket(String id, String reply) async {
    ticketsNotifier.value = ticketsNotifier.value
        .map((t) => t.id == id
            ? t.copyWith(status: 'resolved', adminReply: reply.trim())
            : t)
        .toList();
    final client = _client;
    if (client != null && !id.startsWith('local_')) {
      try {
        await client.from('support_tickets').update({
          'status': 'resolved',
          'admin_reply': reply.trim(),
        }).eq('id', id);
      } catch (_) {}
    }
  }

  static Future<void> reportError({
    required String errorMessage,
    String stackTrace = '',
    String screen = '',
  }) async {
    final log = AppErrorLog(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      screen: screen,
      errorMessage: errorMessage,
      stackTrace: stackTrace,
      platform: defaultTargetPlatform.name,
      createdAt: DateTime.now(),
    );
    errorLogsNotifier.value = [log, ...errorLogsNotifier.value.take(49)];

    final client = _client;
    if (client != null && client.auth.currentUser != null) {
      try {
        await client.from('app_error_logs').insert({
          'user_id': client.auth.currentUser?.id,
          'screen': screen,
          'error_message': errorMessage.substring(
            0,
            errorMessage.length.clamp(0, 500),
          ),
          'stack_trace': stackTrace.substring(
            0,
            stackTrace.length.clamp(0, 1500),
          ),
          'platform': defaultTargetPlatform.name,
        });
      } catch (_) {}
    }
  }

  static Future<void> resolveErrorLog(String id) async {
    errorLogsNotifier.value = errorLogsNotifier.value
        .map((e) => e.id == id ? e.copyWith(resolved: true) : e)
        .toList();
    final client = _client;
    if (client != null && !id.startsWith('local_')) {
      try {
        await client
            .from('app_error_logs')
            .update({'resolved': true}).eq('id', id);
      } catch (_) {}
    }
  }

  static Future<void> updateUserRole(String userId, String role) async {
    usersNotifier.value = usersNotifier.value
        .map((u) => u['id'] == userId ? {...u, 'role': role} : u)
        .toList();
    final client = _client;
    if (client != null) {
      try {
        await client.from('profiles').update({'role': role}).eq('id', userId);
      } catch (_) {}
    }
  }

  static List<PromoBanner> activeBannersForBranch(String branch) {
    return bannersNotifier.value.where((b) {
      if (!b.active) return false;
      if (b.targetBranch == 'All' || b.targetBranch.isEmpty) return true;
      return branch.toLowerCase().contains(b.targetBranch.toLowerCase());
    }).toList();
  }
}
