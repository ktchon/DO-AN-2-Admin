import 'package:flutter/material.dart';
import 'package:kc_admin_panel/Admin/screens/banner/banners_screen.dart';
import 'package:kc_admin_panel/Admin/screens/brand/brands_screen.dart';
import 'package:kc_admin_panel/Admin/screens/category/categories_screen.dart';
import 'package:kc_admin_panel/Admin/screens/coupon/coupons_screen.dart';
import 'package:kc_admin_panel/Admin/screens/dashboard/admin_dashboard_screen.dart'
    show AdminDashboardScreen;
import 'package:kc_admin_panel/Admin/screens/login/login_screen.dart';
import 'package:kc_admin_panel/Admin/screens/media/media_screen.dart';
import 'package:kc_admin_panel/Admin/screens/notification/notifications_screen.dart';
import 'package:kc_admin_panel/Admin/screens/order/order_screen.dart';
import 'package:kc_admin_panel/Admin/screens/products/product_approval_screen.dart';
import 'package:kc_admin_panel/Admin/screens/products/products_screen.dart';
import 'package:kc_admin_panel/Admin/screens/profile/profile_screen.dart';
import 'package:kc_admin_panel/Admin/screens/report/reports_screen.dart';
import 'package:kc_admin_panel/Admin/screens/seller/seller_approval_screen.dart';
import 'package:kc_admin_panel/Admin/screens/seller/seller_list_screen.dart';
import 'package:kc_admin_panel/Admin/screens/setting/settings_screen.dart';
import 'package:kc_admin_panel/Admin/screens/user/customer_screen.dart';
import 'package:kc_admin_panel/routes/routes.dart';

class MyAdminApp extends StatelessWidget {
  const MyAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bảng Quản Trị',
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.adminLogin,
      routes: {
        AppRoutes.adminLogin: (context) => const AdminLoginScreen(),
        AppRoutes.adminDashboard: (context) => const AdminDashboardScreen(),
        AppRoutes.order: (context) => const OrdersScreen(),
        AppRoutes.customer: (context) => const CustomersScreen(),
        // Seller management
        AppRoutes.sellerApproval: (context) => const SellerApprovalScreen(),
        AppRoutes.productApproval: (context) => const ProductApprovalScreen(),
        AppRoutes.sellerList: (context) => const SellerListScreen(),
        
        AppRoutes.report: (context) => const ReportsScreen(),
        AppRoutes.product: (context) => const ProductsScreen(),
        AppRoutes.categories: (context) => const CategoriesScreen(),
        AppRoutes.brand: (context) => const BrandsScreen(),
        AppRoutes.banner: (context) => const BannersScreen(),
        AppRoutes.coupon: (context) => const CouponsScreen(),
        AppRoutes.media: (context) => const MediaScreen(),
        AppRoutes.notification: (context) => const NotificationsScreen(),
        AppRoutes.profile: (context) => const ProfileScreen(),
        AppRoutes.setting: (context) => const SettingsScreen(),
      },
      theme: ThemeData(
        fontFamily: 'Roboto',
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontFamily: 'Roboto'),
        ),
      ),
    );
  }
}
