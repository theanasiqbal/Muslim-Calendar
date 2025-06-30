
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'base_view_model.dart';

abstract class BaseStatelessWidget<VM extends BaseViewModel>
    extends StatelessWidget {
  final VM? viewModel;

  const BaseStatelessWidget({Key? key, required this.viewModel})
      : super(key: key);

  void loadPageData({value});

  Widget buildBody(BuildContext context);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ChangeNotifierProvider.value(
        value: viewModel,
        child: StatefulWrapper(
            onDispose: () {},
            didDependenciesChange: () {},
            onInit: () => loadPageData(),
            child: buildBody(context)),
      ),
    );
  }
}

class StatefulWrapper extends StatefulWidget {
  final Widget child;
  final Function onInit;
  final Function didDependenciesChange;
  final Function onDispose;

  const StatefulWrapper(
      {Key? key,
      required this.child,
      required this.onInit,
      required this.didDependenciesChange,
      required this.onDispose})
      : super(key: key);

  @override
  State<StatefulWrapper> createState() => _StatefulWrapperState();
}

class _StatefulWrapperState extends State<StatefulWrapper> {
  @override
  void initState() {
    widget.onInit();
    super.initState();
  }

  @override
  void didChangeDependencies() {
    widget.didDependenciesChange();
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
