
import 'package:codiant/navigation/route_name.dart';
import 'package:codiant/screen/furniture_detail_page.dart';
import 'package:codiant/screen/furniture_list_page.dart';
import 'package:flutter/material.dart';


abstract class AppRouter {

  static Route generateRoute(RouteSettings settings) {
    switch(settings.name) {
      case RouteName.furnitureListPage:
        return MaterialPageRoute(builder: (_) => const FurnitureListPage());
      case RouteName.furnitureDetailPage:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(builder: (_) => FurnitureDetailPage(params: args));
      default:
        return MaterialPageRoute(
            builder: (_) => Scaffold(
              body: Center(
                  child: Text('No route defined for ${settings.name}')),
            ));
    }

  }

}