// Session 6 exercise (part C): your own end-to-end journey.
//
// Run on Windows (one file at a time on desktop):
//   flutter test integration_test/cliq_journey_test.dart -d windows
//
// Journey to automate:
//   1. Sign in (helpers.dart -> signIn)
//   2. Switch the backend to pending CliQ transfers:
//        deps.scenario.scenario = ApiScenario.pendingTransfers;
//   3. Send a CliQ transfer of JOD 20.000 to SARA22 from the Current JOD account
//   4. The receipt shows status "Pending"
//   5. History -> filter "Pending" -> the transfer is listed
//   6. Back on the dashboard, Current JOD available balance is JOD 2,430.000
//
// Use app_journey_test.dart as the model.

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pending CliQ transfer appears under the Pending filter', (tester) async {
    // TODO
  }, skip: true);
}
