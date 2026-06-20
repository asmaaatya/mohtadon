// GENERATED FILE - DO NOT EDIT

import 'package:flutter/material.dart';
import '../../home.dart';

class HomeScreen extends BaseView<HomeCubit, HomeState> {
  HomeScreen({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) =>
      AppBar(title: const Text('Home Screen'));
  @override
  Widget body(BuildContext context, HomeState state) =>
      Scaffold(body: Center(child: const Text('Welcome to Home feature!')));
}
