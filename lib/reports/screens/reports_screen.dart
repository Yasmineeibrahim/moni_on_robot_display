import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/custom widgets/layout/illustrated_list.dart';

class Reports extends StatelessWidget {
  const Reports({super.key});

  @override
  Widget build(BuildContext context) {
    return const IllustratedList(
      image: 'lib/assets/reports/reports-illustration_image-61@2x.png',
      imageWidth: 440,
      heading: 'Recent Reports',
      count: '2 rooms',
      items: [
        ('ROOM 1', 'Scan Date: 23/11/2026'),
        ('ROOM 2', 'Scan Date: 23/11/2026'),
      ],
    );
  }
}
