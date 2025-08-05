import 'package:flutter/material.dart';

import '../../../common/widgets/custom_app_bar.dart';

class AddEvent extends StatefulWidget {
  const AddEvent({super.key});

  @override
  State<AddEvent> createState() => _AddEventState();
}

class _AddEventState extends State<AddEvent> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: const Scaffold(
        appBar: CustomAppBar(title: '1446', showLeading: true,),
        body: Center(
          child: Text("Add Event"),
        ),
      ),
    );
  }
}
