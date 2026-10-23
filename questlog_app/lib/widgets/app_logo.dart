import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: kOrange,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.sports_esports,
            color: Colors.white,
            size: 21,
          ),
        ),
        const SizedBox(width: 9),
        const Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Quest',
                style: TextStyle(color: Colors.white),
              ),
              TextSpan(
                text: 'Log',
                style: TextStyle(color: kOrange),
              ),
            ],
          ),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
