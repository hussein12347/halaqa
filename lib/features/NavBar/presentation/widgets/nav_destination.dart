import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NavDestination {
  const NavDestination({
    required this.label,
    required this.svgPath,
    required this.fallbackIcon,
  });

  final String label;
  final String svgPath;
  final IconData fallbackIcon;
}

Widget buildNavSvgIcon(
  String path, {
  required Color color,
  double size = 22,
}) {
  return SvgPicture.asset(
    path,
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
  );
}

