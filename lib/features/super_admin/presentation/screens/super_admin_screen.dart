import 'package:fitnessapp/app/routes.dart';
import 'package:fitnessapp/features/auth/services/auth_service.dart';
import 'package:fitnessapp/features/super_admin/services/super_admin_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SuperAdminScreen extends StatefulWidget {
  const SuperAdminScreen({super.key});

  @override
  State<SuperAdminScreen> createState() => _SuperAdminScreenState();
}

class _SuperAdminScreenState extends State<SuperAdminScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _bannerTitleCtrl = TextEditingController();
  final _bannerSubCtrl = TextEditingController();
  final _bannerCtaCtrl = TextEditingController();
  final _notifTitleCtrl = TextEditingController();
  final _notifBodyCtrl = TextEditingController();
  String _userQuery = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    SuperAdminService.loadAdminDashboard();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _bannerTitleCtrl.dispose();
    _bannerSubCtrl.dispose();
    _bannerCtaCtrl.dispose();
    _notifTitleCtrl.dispose();
    _notifBodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: const Text(
          'Unit 45 · Super Admin',
          style: TextStyle(fontFamily: 'ClashDisplay', fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: SuperAdminService.loadAdminDashboard,
            icon: const Icon(Icons.refresh_rounded),
          ),
          TextButton.icon(
            onPressed: () async {
              await AuthService.signOut();
              if (context.mounted) context.go(AppRoutes.login);
            },
            icon: const Icon(Icons.logout_rounded, color: Colors.white70, size: 18),
            label: const Text('Log out', style: TextStyle(color: Colors.white70)),
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: const Color(0xFFA78BFA),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Controls'),
            Tab(text: 'Issues & Tickets'),
            Tab(text: 'Ads & Promos'),
            Tab(text: 'Users & Roles'),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: TabBarView(
            controller: _tabs,
            children: [
              _buildControlsTab(),
              _buildIssuesTab(),
              _buildPromosTab(),
              _buildUsersTab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlsTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: SuperAdminService.maintenanceModeNotifier,
          builder: (context, enabled, _) => Card(
            child: SwitchListTile(
              title: const Text(
                'Maintenance Mode',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                enabled
                    ? 'App is locked for members. Only Super Admin can access.'
                    : 'App is live for all members and coaches.',
              ),
              value: enabled,
              activeThumbColor: const Color(0xFFDC2626),
              onChanged: (v) => SuperAdminService.setMaintenanceMode(enabled: v),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Feature Flags',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ValueListenableBuilder<Map<String, bool>>(
          valueListenable: SuperAdminService.featureFlagsNotifier,
          builder: (context, flags, _) => Card(
            child: Column(
              children: flags.entries.map((e) {
                return SwitchListTile(
                  title: Text(e.key.toUpperCase()),
                  value: e.value,
                  onChanged: (v) => SuperAdminService.setFeatureFlag(e.key, v),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIssuesTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Support Tickets',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ValueListenableBuilder<List<SupportTicket>>(
          valueListenable: SuperAdminService.ticketsNotifier,
          builder: (context, tickets, _) {
            if (tickets.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No support tickets yet.'),
                ),
              );
            }
            return Column(
              children: tickets.map((t) {
                return Card(
                  child: ListTile(
                    title: Text(t.subject, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${t.userEmail} • ${t.message}'),
                    trailing: t.status == 'resolved'
                        ? const Chip(label: Text('Resolved'))
                        : TextButton(
                            onPressed: () => SuperAdminService.resolveTicket(
                              t.id,
                              'Resolved by Super Admin',
                            ),
                            child: const Text('Resolve'),
                          ),
                  ),
                );
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 20),
        const Text(
          'App Error Logs',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        ValueListenableBuilder<List<AppErrorLog>>(
          valueListenable: SuperAdminService.errorLogsNotifier,
          builder: (context, logs, _) {
            if (logs.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No error logs recorded.'),
                ),
              );
            }
            return Column(
              children: logs.map((l) {
                return Card(
                  child: ListTile(
                    title: Text(l.errorMessage, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text('${l.platform} • ${l.screen}'),
                    trailing: l.resolved
                        ? const Chip(label: Text('Fixed'))
                        : TextButton(
                            onPressed: () => SuperAdminService.resolveErrorLog(l.id),
                            child: const Text('Mark Fixed'),
                          ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPromosTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Create In-App Ad / Promo Banner',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _bannerTitleCtrl,
                  decoration: const InputDecoration(labelText: 'Banner Title', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _bannerSubCtrl,
                  decoration: const InputDecoration(labelText: 'Subtitle / Offer', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _bannerCtaCtrl,
                  decoration: const InputDecoration(labelText: 'CTA Link (optional)', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () async {
                    if (_bannerTitleCtrl.text.trim().isEmpty) return;
                    await SuperAdminService.createBanner(
                      title: _bannerTitleCtrl.text,
                      subtitle: _bannerSubCtrl.text,
                      ctaUrl: _bannerCtaCtrl.text,
                    );
                    _bannerTitleCtrl.clear();
                    _bannerSubCtrl.clear();
                    _bannerCtaCtrl.clear();
                  },
                  child: const Text('Publish Banner'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ValueListenableBuilder<List<PromoBanner>>(
          valueListenable: SuperAdminService.bannersNotifier,
          builder: (context, banners, _) => Column(
            children: banners
                .map((b) => Card(
                      child: SwitchListTile(
                        title: Text(b.title),
                        subtitle: Text(b.subtitle),
                        value: b.active,
                        onChanged: (v) => SuperAdminService.toggleBanner(b.id, v),
                      ),
                    ))
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Send Promo Notification',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notifTitleCtrl,
                  decoration: const InputDecoration(labelText: 'Notification Title', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _notifBodyCtrl,
                  decoration: const InputDecoration(labelText: 'Message Body', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () async {
                    if (_notifTitleCtrl.text.trim().isEmpty) return;
                    await SuperAdminService.sendPromoNotification(
                      title: _notifTitleCtrl.text,
                      body: _notifBodyCtrl.text,
                    );
                    _notifTitleCtrl.clear();
                    _notifBodyCtrl.clear();
                  },
                  child: const Text('Broadcast Promo'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUsersTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Search users by name or email...',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _userQuery = v.trim().toLowerCase()),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ValueListenableBuilder<List<Map<String, dynamic>>>(
              valueListenable: SuperAdminService.usersNotifier,
              builder: (context, users, _) {
                final filtered = users.where((u) {
                  if (_userQuery.isEmpty) return true;
                  final name = (u['full_name'] ?? '').toString().toLowerCase();
                  final email = (u['email'] ?? '').toString().toLowerCase();
                  return name.contains(_userQuery) || email.contains(_userQuery);
                }).toList();
                if (filtered.isEmpty) {
                  return const Center(child: Text('No users found.'));
                }
                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final u = filtered[i];
                    final role = u['role']?.toString() ?? 'member';
                    return Card(
                      child: ListTile(
                        title: Text(u['full_name']?.toString() ?? 'Unnamed'),
                        subtitle: Text('${u['email'] ?? ''} • ${u['gym_branch'] ?? ''}'),
                        trailing: DropdownButton<String>(
                          value: ['member', 'trainer', 'admin', 'super_admin'].contains(role)
                              ? role
                              : 'member',
                          items: const [
                            DropdownMenuItem(value: 'member', child: Text('Member')),
                            DropdownMenuItem(value: 'trainer', child: Text('Trainer')),
                            DropdownMenuItem(value: 'admin', child: Text('Admin')),
                            DropdownMenuItem(value: 'super_admin', child: Text('Super Admin')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              SuperAdminService.updateUserRole(
                                u['id'].toString(),
                                val,
                              );
                            }
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
