import 'package:flutter/material.dart';

/// A slightly enhanced Card with consistent padding, elevation and soft shadow
class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double elevation;
  final BorderRadiusGeometry borderRadius;

  const PremiumCard({
    Key? key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.elevation = 8,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: elevation,
      shape: RoundedRectangleBorder(borderRadius: borderRadius),
      shadowColor: theme.shadowColor,
      color: theme.cardColor,
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}
