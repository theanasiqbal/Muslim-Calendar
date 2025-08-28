import 'package:flutter/material.dart';

class MoreMenuTile extends StatelessWidget {
  final Widget icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;
  final bool showArrow;

  const MoreMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: icon,
      title: Text(
        title,
        style: TextStyle(color: isDestructive ? Colors.red : null),
      ),
      trailing: showArrow
          ? Icon(Icons.arrow_forward_ios,
              size: 16, color: isDestructive ? Colors.red : null)
          : null,
      onTap: onTap,
    );
  }
}
