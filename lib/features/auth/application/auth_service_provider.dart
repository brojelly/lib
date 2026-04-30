import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/auth/auth_service.dart';
import '../../../services/auth/auth_state_provider.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthService(client);
});
