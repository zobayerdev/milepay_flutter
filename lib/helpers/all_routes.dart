import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:milepay_flutter/features/auth/presentation/login_screen.dart';
import 'package:milepay_flutter/features/auth/presentation/splash_screen.dart';
import 'package:milepay_flutter/features/clients/presentation/client_details_screen.dart';
import 'package:milepay_flutter/features/clients/presentation/clients_screen.dart';
import 'package:milepay_flutter/features/dashboard/presentation/dashboard_screen.dart';
import 'package:milepay_flutter/features/meetings/presentation/meetings_screen.dart';
import 'package:milepay_flutter/features/projects/model/project_model.dart';
import 'package:milepay_flutter/features/projects/presentation/project_details_screen.dart';
import 'package:milepay_flutter/features/projects/presentation/project_form_screen.dart';
import 'package:milepay_flutter/features/projects/presentation/projects_screen.dart';
import 'package:milepay_flutter/features/settings/presentation/settings_screen.dart';
import 'package:milepay_flutter/features/transactions/model/transaction_model.dart';
import 'package:milepay_flutter/features/transactions/presentation/transaction_form_screen.dart';
import 'package:milepay_flutter/features/transactions/presentation/transactions_screen.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/main_navigation_screen.dart';

enum RouteTransitionType { smoothFadeScale, slideRight, slideUp, cupertino }

final class Routes {
  static final Routes _routes = Routes._internal();

  Routes._internal();

  static Routes get instance => _routes;

  static const splashScreen = '/splashScreen';
  static const logInScreen = '/logInScreen';
  static const mainNavigationScreen = '/mainNavigationScreen';
  static const dashboardScreen = '/dashboardScreen';
  static const projectsScreen = '/projectsScreen';
  static const projectDetailsScreen = '/projectDetailsScreen';
  static const projectFormScreen = '/projectFormScreen';
  static const transactionsScreen = '/transactionsScreen';
  static const transactionFormScreen = '/transactionFormScreen';
  static const meetingsScreen = '/meetingsScreen';
  static const clientsScreen = '/clientsScreen';
  static const clientDetailsScreen = '/clientDetailsScreen';
  static const settingsScreen = '/settingsScreen';
}

final class RouteGenerator {
  static final RouteGenerator _routeGenerator = RouteGenerator._internal();

  RouteGenerator._internal();

  static RouteGenerator get instance => _routeGenerator;

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    final args = settings.arguments is Map<String, dynamic>
        ? settings.arguments as Map<String, dynamic>
        : null;

    switch (settings.name) {
      case Routes.splashScreen:
        return _buildSmoothRoute(
          widget: const SplashScreen(),
          settings: settings,
        );

      case Routes.logInScreen:
        return _buildSmoothRoute(
          widget: const LoginScreen(),
          settings: settings,
        );

      case Routes.mainNavigationScreen:
        return _buildSmoothRoute(
          widget: const MainNavigationScreen(),
          settings: settings,
        );

      case Routes.dashboardScreen:
        return _buildSmoothRoute(
          widget: const DashboardScreen(),
          settings: settings,
        );

      case Routes.projectsScreen:
        return _buildSmoothRoute(
          widget: const ProjectsScreen(),
          settings: settings,
        );

      case Routes.projectDetailsScreen:
        final projectId = parseInt(args?['id']);
        return _buildSmoothRoute(
          widget: ProjectDetailsScreen(projectId: projectId),
          settings: settings,
        );

      case Routes.projectFormScreen:
        return _buildSmoothRoute(
          widget: ProjectFormScreen(
            project: args?['project'] is ProjectModel
                ? args!['project'] as ProjectModel
                : null,
            preselectedClientId: args?['clientId'] is int
                ? args!['clientId'] as int
                : null,
          ),
          settings: settings,
        );

      case Routes.transactionsScreen:
        return _buildSmoothRoute(
          widget: const TransactionsScreen(),
          settings: settings,
        );

      case Routes.transactionFormScreen:
        return _buildSmoothRoute(
          widget: TransactionFormScreen(
            transaction: args?['transaction'] is TransactionModel
                ? args!['transaction'] as TransactionModel
                : null,
            preselectedProjectId: args?['projectId'] is int
                ? args!['projectId'] as int
                : null,
            preselectedType: args?['type'] is String
                ? args!['type'] as String
                : null,
          ),
          settings: settings,
        );

      case Routes.meetingsScreen:
        return _buildSmoothRoute(
          widget: const MeetingsScreen(),
          settings: settings,
        );

      case Routes.clientsScreen:
        return _buildSmoothRoute(
          widget: const ClientsScreen(),
          settings: settings,
        );

      case Routes.clientDetailsScreen:
        final clientId = parseInt(args?['id']);
        return _buildSmoothRoute(
          widget: ClientDetailsScreen(clientId: clientId),
          settings: settings,
        );

      case Routes.settingsScreen:
        return _buildSmoothRoute(
          widget: const SettingsScreen(),
          settings: settings,
        );

      default:
        return _errorRoute(settings);
    }
  }

  static Route<dynamic> _buildSmoothRoute({
    required Widget widget,
    required RouteSettings settings,
    RouteTransitionType transitionType = RouteTransitionType.smoothFadeScale,
  }) {
    if (transitionType == RouteTransitionType.cupertino) {
      return CupertinoPageRoute(
        builder: (context) => widget,
        settings: settings,
      );
    }

    return FadedTransitionRoute(
      widget: widget,
      settings: settings,
      transitionType: transitionType,
    );
  }

  static Route<dynamic> _errorRoute(RouteSettings settings) {
    return _buildSmoothRoute(
      widget: Scaffold(
        body: Center(child: Text('No route defined for ${settings.name}')),
      ),
      settings: settings,
    );
  }
}

class FadedTransitionRoute extends PageRouteBuilder {
  final Widget widget;
  @override
  final RouteSettings settings;
  final RouteTransitionType transitionType;

  FadedTransitionRoute({
    required this.widget,
    required this.settings,
    this.transitionType = RouteTransitionType.smoothFadeScale,
    Duration duration = const Duration(milliseconds: 320),
    Duration reverseDuration = const Duration(milliseconds: 260),
  }) : super(
         settings: settings,
         transitionDuration: duration,
         reverseTransitionDuration: reverseDuration,
         pageBuilder:
             (
               BuildContext context,
               Animation<double> animation,
               Animation<double> secondaryAnimation,
             ) {
               return widget;
             },
         transitionsBuilder:
             (
               BuildContext context,
               Animation<double> animation,
               Animation<double> secondaryAnimation,
               Widget child,
             ) {
               final curvedAnimation = CurvedAnimation(
                 parent: animation,
                 curve: Curves.easeOutCubic,
                 reverseCurve: Curves.easeInCubic,
               );

               switch (transitionType) {
                 case RouteTransitionType.slideRight:
                   return SlideTransition(
                     position: Tween<Offset>(
                       begin: const Offset(0.08, 0.0),
                       end: Offset.zero,
                     ).animate(curvedAnimation),
                     child: FadeTransition(
                       opacity: curvedAnimation,
                       child: child,
                     ),
                   );

                 case RouteTransitionType.slideUp:
                   return SlideTransition(
                     position: Tween<Offset>(
                       begin: const Offset(0.0, 0.06),
                       end: Offset.zero,
                     ).animate(curvedAnimation),
                     child: FadeTransition(
                       opacity: curvedAnimation,
                       child: child,
                     ),
                   );

                 case RouteTransitionType.cupertino:
                 case RouteTransitionType.smoothFadeScale:
                   return FadeTransition(
                     opacity: curvedAnimation,
                     child: ScaleTransition(
                       scale: Tween<double>(
                         begin: 0.98,
                         end: 1.0,
                       ).animate(curvedAnimation),
                       child: child,
                     ),
                   );
               }
             },
       );
}
