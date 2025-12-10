import 'package:contact_list/app/app.dart';
import 'package:contact_list/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}
