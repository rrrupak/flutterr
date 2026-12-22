import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/app_store.dart';
import '../../theme/brand_theme.dart';
import '../../widgets/product_widgets.dart';

class CustomerAccountPage extends StatelessWidget {
  final VoidCallback? onOpenOrdersTab;
  const CustomerAccountPage({super.key, this.onOpenOrdersTab});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final user = store.currentUser;
    final cs = Theme.of(context).colorScheme;
    final orders = store.myOrders;
    final requests = store.myRequests;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 108),
      children: [
        // Customer Profile Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: BrandColors.bannerGradient,
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: const Icon(Icons.person, size: 30, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Customer',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user?.email ?? '',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12.5,
                      ),
                    ),
                    Text(
                      user?.phone ?? '',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // My Orders section with live Admin status tracking
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'My Orders',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              '${orders.length} total',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (orders.isEmpty)
          BrandCard(
            padding: const EdgeInsets.all(16),
            child: Text(
              'No orders yet. Once you purchase a device, track its live status here.',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
            ),
          )
        else
          ...orders.map(
            (o) => BrandCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          o.id,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: o.status.color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          o.status.label,
                          style: TextStyle(
                            color: o.status.color,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    o.items
                        .map((e) => '${e.qty}× ${e.productName} (${e.sellerName})')
                        .join('\n'),
                    style: const TextStyle(fontSize: 12.5, height: 1.35),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${o.paymentMethod.title} · ${o.paymentStatus}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        money(o.total),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'TXN: ${o.transactionId} · ${shortDate(o.createdAt)}',
                    style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                  ),
                  if (o.status != OrderStatus.cancelled) ...[
                    const SizedBox(height: 10),
                    _OrderStatusBar(status: o.status),
                  ],
                ],
              ),
            ),
          ),

        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'My Repair & Device Requests',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            TextButton.icon(
              onPressed: () => showRequestSheet(context),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('New'),
            ),
          ],
        ),
        if (requests.isEmpty)
          BrandCard(
            padding: const EdgeInsets.all(14),
            child: Text(
              'Need a specific phone or mobile repair? Submit a request anytime.',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
            ),
          )
        else
          ...requests.map(
            (r) => BrandCard(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: r.type.color.withValues(alpha: 0.16),
                    child: Icon(r.type.icon, color: r.type.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${r.deviceModel} · ${r.type.label}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          r.details,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: r.status.color.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      r.status.label,
                      style: TextStyle(
                        color: r.status.color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

        const SizedBox(height: 16),
        const Text(
          'Contact The Mobile Chapter',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        BrandCard(
          child: Column(
            children: [
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: BrandColors.blue.withValues(alpha: 0.16),
                  child: const Icon(Icons.phone_outlined, color: BrandColors.sky),
                ),
                title: const Text('Call Store'),
                subtitle: const Text(BrandInfo.phoneDisplay),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => launchExternalLink(
                  context,
                  'tel:${BrandInfo.phoneRaw}',
                  fallbackCopyValue: BrandInfo.phoneDisplay,
                  label: 'Phone',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: BrandColors.whatsapp.withValues(alpha: 0.16),
                  child: const Icon(
                    Icons.chat_outlined,
                    color: BrandColors.whatsapp,
                  ),
                ),
                title: const Text('WhatsApp Chat'),
                subtitle: const Text('Tap to chat with our store team'),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => launchExternalLink(
                  context,
                  BrandInfo.whatsappUrl,
                  label: 'WhatsApp link',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: BrandColors.instagramGradient,
                  ),
                  child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 20),
                ),
                title: const Text('Instagram'),
                subtitle: const Text(BrandInfo.instagramHandle),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => launchExternalLink(
                  context,
                  BrandInfo.instagramUrl,
                  label: 'Instagram',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: BrandColors.indigo.withValues(alpha: 0.16),
                  child: const Icon(Icons.language, color: BrandColors.sky),
                ),
                title: const Text('Website'),
                subtitle: const Text(BrandInfo.website),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => launchExternalLink(
                  context,
                  BrandInfo.websiteUrl,
                  label: 'Website',
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),
        BrandCard(
          child: Column(
            children: [
              if (!store.isFirebaseConnected) ...[
                ListTile(
                  leading: const Icon(
                    Icons.admin_panel_settings_outlined,
                    color: BrandColors.mint,
                  ),
                  title: const Text('Switch to Business Admin Portal'),
                  subtitle: const Text('Preview store owner dashboard (demo)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => store.switchToDemoRole(UserRole.admin),
                ),
                const Divider(height: 1),
              ],
              ListTile(
                leading: const Icon(Icons.logout, color: BrandColors.danger),
                title: const Text(
                  'Sign out',
                  style: TextStyle(color: BrandColors.danger),
                ),
                onTap: store.logout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OrderStatusBar extends StatelessWidget {
  final OrderStatus status;
  const _OrderStatusBar({required this.status});

  @override
  Widget build(BuildContext context) {
    const steps = [
      OrderStatus.pending,
      OrderStatus.confirmed,
      OrderStatus.shipped,
      OrderStatus.delivered,
    ];
    final currentIdx = steps.indexOf(status);

    return Row(
      children: List.generate(steps.length, (i) {
        final done = i <= currentIdx;
        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i == 0
                          ? Colors.transparent
                          : (done ? BrandColors.mint : BrandColors.borderDark),
                    ),
                  ),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? BrandColors.mint : BrandColors.borderDark,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i == steps.length - 1
                          ? Colors.transparent
                          : (i < currentIdx
                              ? BrandColors.mint
                              : BrandColors.borderDark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                steps[i].label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                  color: done ? BrandColors.mint : BrandColors.textDim,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
