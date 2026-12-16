import 'package:flutter/material.dart';
import 'package:moni_on_robot_display/custom widgets/layout/illustrated_list.dart';

class Projects extends StatelessWidget {
  const Projects({super.key});

  @override
  Widget build(BuildContext context) {
    return const IllustratedList(
      image: 'lib/assets/projects/image 67.png',
      imageWidth: 390,
      heading: 'Recent Projects',
      count: '2 projects',
      items: [
        ('PROJECT 1', 'Scan Date: 23/11/2026'),
        ('PROJECT 2', 'Scan Date: 23/11/2026'),
      ],
    );
  }
}
