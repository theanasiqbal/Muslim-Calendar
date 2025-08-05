import 'package:flutter/material.dart';

import '../../../common/widgets/custom_app_bar.dart';

class PrayerScreen extends StatefulWidget {
  const PrayerScreen({super.key});

  @override
  State<PrayerScreen> createState() => _PrayerScreenState();
}

class _PrayerScreenState extends State<PrayerScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: const Scaffold(
        appBar: CustomAppBar(title: '1446', showLeading: true,),
        body: Center(
          child: Text("Prayer Screen"),
        ),
      ),
    );
  }
}
