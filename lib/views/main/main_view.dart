import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/main_controller.dart';
import '../../controllers/notifications_controller.dart';
import '../home/home_view.dart';
import '../complaints/complaints_list_view.dart';
import '../notifications/notifications_view.dart';
import '../profile/profile_view.dart';

class MainView extends StatelessWidget {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MainController());
    // Initialize notifications controller to get count
    Get.put(NotificationsController());

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );

    final List<Widget> pages = [
      const HomeView(),
      const ComplaintsListView(),
      const NotificationsView(),
      const ProfileView(),
    ];

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFFAFAFA),
      body: Obx(() => IndexedStack(
        index: controller.currentIndex.value,
        children: pages,
      )),
      bottomNavigationBar: _CleanTabBar(controller: controller),
    );
  }
}

// ══════════════════════════════════════════════════════════════
// CLEAN TAB BAR
// ══════════════════════════════════════════════════════════════

class _CleanTabBar extends StatelessWidget {
  final MainController controller;

  const _CleanTabBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).padding.bottom + 10,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            height: 65,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.white.withOpacity(0.85),
              border: Border.all(
                color: Colors.grey.withOpacity(0.1),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Obx(() => Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.home_rounded,
                  label: 'الرئيسية',
                  isActive: controller.currentIndex.value == 0,
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.article_rounded,
                  label: 'شكاوى',
                  isActive: controller.currentIndex.value == 1,
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.notifications_rounded,
                  label: 'الإشعارات',
                  isActive: controller.currentIndex.value == 2,
                  showBadge: true,
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.person_rounded,
                  label: 'حسابي',
                  isActive: controller.currentIndex.value == 3,
                ),
              ],
            )),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required bool isActive,
    bool showBadge = false,
  }) {
    const activeColor = Color(0xFF2D3436);
    final inactiveColor = Colors.grey[400]!;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        controller.changePage(index);
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 70,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isActive
                        ? activeColor.withOpacity(0.1)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: isActive ? activeColor : inactiveColor,
                  ),
                ),
                // ✅ Dynamic Badge - يعرض فقط عدد الإشعارات غير المقروءة
                if (showBadge)
                  Obx(() {
                    try {
                      final notificationsController = Get.find<NotificationsController>();
                      // ✅ استخدام unreadCount بدلاً من notifications.length
                      final count = notificationsController.unreadCount.value;

                      if (count == 0) return const SizedBox.shrink();

                      return Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE74C3C),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.white,
                              width: 1.5,
                            ),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            count > 99 ? '99+' : '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              height: 1,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    } catch (e) {
                      return const SizedBox.shrink();
                    }
                  }),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 9,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}