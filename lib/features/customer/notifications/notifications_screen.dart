import 'package:flutter/material.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/inline_notice.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../demo/models/localized_text.dart';
import '../../../demo/state/demo_controller.dart';
import 'access_request_card.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/icons/app_icon.dart';

/// Sample in-app reminders. Opening the screen marks them read locally.
/// No real push notifications exist in the demo.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  /// Unread ids captured on open, so they stay highlighted while viewed.
  late final Set<String> _unreadOnOpen;

  @override
  void initState() {
    super.initState();
    final demo = DemoScope.read(context);
    _unreadOnOpen = {
      for (final n in demo.data.notifications)
        if (!n.isRead) n.id,
    };
    // Mark read after this frame so listeners are not notified mid-build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _unreadOnOpen.isNotEmpty) demo.markNotificationsRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = DemoScope.of(context).data;
    final notifications = data.notifications;
    final requests = data.pendingAccessRequests(data.carOwner.id);
    final format = AppFormat.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: PageBody(
        children: [
          InlineNotice(
            message: l10n.notificationsDemoNote,
            tone: StatusTone.info,
          ),
          if (requests.isNotEmpty) ...[
            SectionHeader(l10n.accessRequestsTitle),
            for (final r in requests)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AccessRequestCard(customerId: r.id),
              ),
            SectionHeader(l10n.notificationsTitle),
          ],
          const SizedBox(height: AppSpacing.md),
          if (notifications.isEmpty)
            Text(l10n.noNotifications, style: text.bodySmall)
          else
            GlassCard(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (i, n) in notifications.indexed) ...[
                    if (i > 0) const Divider(),
                    ListTile(
                      leading: AppIconView(
                        _unreadOnOpen.contains(n.id)
                            ? AppIcon.notificationsActive
                            : AppIcon.notificationsNone,
                      ),
                      title: Text(
                        n.title.of(context),
                        style: _unreadOnOpen.contains(n.id)
                            ? text.titleSmall
                            : text.bodyLarge,
                      ),
                      subtitle: Text(
                        '${n.body.of(context)}\n${format.date(n.createdAt)}',
                      ),
                      isThreeLine: true,
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
