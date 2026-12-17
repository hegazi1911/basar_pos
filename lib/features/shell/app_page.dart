import 'package:flutter/material.dart';

import '../../data/models/models.dart';

/// Every screen the sidebar can open.
enum AppPage {
  dashboard,
  order,
  orders,
  myOrders,
  shifts,
  purchases,
  expenses,
  stock,
  prices,
  team,
  reports,
}

class NavItem {
  const NavItem(this.page, this.label, this.icon);

  final AppPage page;
  final String label;
  final IconData icon;
}

const List<NavItem> navItems = <NavItem>[
  NavItem(AppPage.dashboard, 'لوحة الإدارة', Icons.dashboard_outlined),
  NavItem(AppPage.order, 'إنشاء طلب العميل', Icons.point_of_sale_outlined),
  NavItem(AppPage.orders, 'الطلبات', Icons.receipt_long_outlined),
  NavItem(AppPage.myOrders, 'أوردراتى', Icons.person_outline),
  NavItem(AppPage.shifts, 'إدارة اليومية', Icons.schedule_outlined),
  NavItem(AppPage.purchases, 'المشتريات', Icons.shopping_bag_outlined),
  NavItem(AppPage.expenses, 'المصروفات', Icons.receipt_long_outlined),
  NavItem(AppPage.stock, 'إدخال المخزون', Icons.inventory_2_outlined),
  NavItem(AppPage.prices, 'إدارة الأسعار', Icons.sell_outlined),
  NavItem(AppPage.team, 'فريق العمل', Icons.groups_outlined),
  NavItem(AppPage.reports, 'التقارير', Icons.bar_chart_outlined),
];

/// What the sidebar shows for a role. An employee works the counter: the order
/// screen and nothing else. The supervisor keeps the whole shop.
List<NavItem> navItemsFor(StaffRole role) {
  if (role == StaffRole.supervisor) {
    // المشرف عنده الطلبات الكاملة، فمش محتاج أوردراتى.
    return navItems
        .where((NavItem item) => item.page != AppPage.myOrders)
        .toList(growable: false);
  }
  return navItems
      .where((NavItem item) =>
          item.page == AppPage.order || item.page == AppPage.myOrders)
      .toList(growable: false);
}

String pageTitle(AppPage page) {
  for (final NavItem item in navItems) {
    if (item.page == page) {
      return item.label;
    }
  }
  return '';
}
