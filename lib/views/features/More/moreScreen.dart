import 'package:flutter/material.dart';

import '../../../common/widgets/custom_app_bar.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: const Scaffold(
        appBar: CustomAppBar(title: '1446', showLeading: true,),
        body: Center(
          child: Text("More Screen"),
        ),
      ),
    );
  }
}
