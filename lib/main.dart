import 'package:flutter/material.dart';

import 'app.dart';
import 'services/auth/auth_service.dart';
import 'services/storage/in_memory_db_repository.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState(
    repository: InMemoryDbRepository(),
    authService: LocalAuthService(),
  );
  runApp(BuyRightAutoApp(appState: appState));
}
