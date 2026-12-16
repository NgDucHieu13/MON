import 'package:material_ui/material_ui.dart';

import 'app/mon_app.dart';
import 'demo/demo_accounts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MonApp(accounts: DemoAccounts()));
}
