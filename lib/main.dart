import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/sensor_cubit.dart';
import 'helpers/hive_helper.dart';
import 'helpers/pengaturan_helper.dart';
import 'screens/dashboard_page.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveHelper().init();
  final pengaturanHelper = await PengaturanHelper.create();
  runApp(AIoTPeringatanDiniApp(pengaturanHelper: pengaturanHelper));
}

class AIoTPeringatanDiniApp extends StatelessWidget {
  const AIoTPeringatanDiniApp({super.key, required this.pengaturanHelper});

  final PengaturanHelper pengaturanHelper;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SensorCubit(
        box: HiveHelper().pembacaanSensorBox,
        pengaturanHelper: pengaturanHelper,
      )..load(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Siaga Bencana',
        theme: AppTheme.light,
        home: const DashboardPage(),
      ),
    );
  }
}
