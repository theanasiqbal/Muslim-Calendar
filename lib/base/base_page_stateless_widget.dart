
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'base_stateless_widget.dart';
import 'base_view_model.dart';

abstract class BasePageStatelessWidget<T extends BaseViewModel>
    extends BaseStatelessWidget<T> {
  const BasePageStatelessWidget({Key? key, required T? viewModel})
      : super(key: key, viewModel: viewModel);

  void onDispose() {}

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: viewModel,
      child: StatefulWrapper(
          onInit: () async => loadPageData(),
          onDispose: () => onDispose(),
          didDependenciesChange: () {},
          child: buildBody(context)),
    );
  }
}
