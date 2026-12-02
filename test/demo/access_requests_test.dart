import 'package:autoteil/core/format/money.dart';
import 'package:autoteil/demo/data/demo_seed_data.dart';
import 'package:autoteil/demo/data/in_memory_demo_repository.dart';
import 'package:autoteil/demo/logic/invoice_logic.dart';
import 'package:autoteil/demo/models/demo_invoice.dart';
import 'package:autoteil/demo/models/demo_people.dart';
import 'package:autoteil/demo/models/localized_text.dart';
import 'package:autoteil/demo/state/demo_controller.dart';
import 'package:flutter_test/flutter_test.dart';

const linked = 'cust-apex-1'; // Youssef Adel at Apex, linked to owner-1

void main() {
  final today = DateTime(2026, 6, 15, 10);
  late InMemoryDemoRepository repo;

  setUp(() => repo = InMemoryDemoRepository(clock: () => today));

  DemoConsentState consent() => repo.customerById(linked)!.consent;
  List<String> pending() =>
      repo.pendingAccessRequests(DemoIds.carOwner).map((c) => c.id).toList();

  InvoiceResult maintenanceInvoice(String draftId) => repo.createInvoice(
    InvoiceDraft(
      draftId: draftId,
      businessId: DemoIds.apex,
      customerId: linked,
      customerName: const LocalizedText.same('Youssef Adel'),
      vehicleId: DemoIds.bmw,
      mileageKm: 69000,
      lines: const [
        InvoiceLineDraft(
          type: InvoiceLineType.service,
          itemId: 'svc-apex-brake-inspection',
          description: LocalizedText.same('Brake inspection'),
          quantity: 1,
          unitPrice: Money.egp(350),
          isMaintenance: true,
        ),
      ],
    ),
  );

  bool inHistory(InvoiceResult r) =>
      repo.historyOf(DemoIds.bmw).any((h) => h.invoiceId == r.invoice.id);

  test('a center request appears for the owner with center and vehicle', () {
    expect(pending(), isEmpty);
    repo.requestConsent(linked);
    final requests = repo.pendingAccessRequests(DemoIds.carOwner);
    expect(requests.map((c) => c.id), [linked]);
    expect(requests.single.businessId, DemoIds.apex);
    expect(requests.single.vehicleIds, contains(DemoIds.bmw));
  });

  test('approval: center sees approved; request leaves the list', () {
    repo.requestConsent(linked);
    repo.respondToAccessRequest(linked, approve: true);
    expect(consent(), DemoConsentState.approved);
    expect(pending(), isEmpty);
  });

  test('rejection: center sees rejected and history is unchanged', () {
    final history = repo.historyOf(DemoIds.bmw).length;
    repo.requestConsent(linked);
    repo.respondToAccessRequest(linked, approve: false);
    expect(consent(), DemoConsentState.rejected);
    expect(pending(), isEmpty);
    expect(repo.historyOf(DemoIds.bmw).length, history);

    // Invoices after rejection stay in the center's records only.
    final result = maintenanceInvoice('after-reject');
    expect(result.history, HistoryOutcome.withheldNoConsent);
    expect(inHistory(result), isFalse);
  });

  test('approval does not backfill invoices created before it', () {
    repo.requestConsent(linked);
    final before = maintenanceInvoice('while-pending');
    expect(before.history, HistoryOutcome.withheldNoConsent);

    repo.respondToAccessRequest(linked, approve: true);
    expect(inHistory(before), isFalse);

    final after = maintenanceInvoice('after-approval');
    expect(after.history, HistoryOutcome.added);
    expect(inHistory(after), isTrue);
  });

  test('only pending requests of this owner can be answered', () {
    // Not requested yet.
    expect(
      () => repo.respondToAccessRequest(linked, approve: true),
      throwsArgumentError,
    );
    // Customer without an AutoTeil account.
    expect(
      () => repo.respondToAccessRequest('cust-apex-2', approve: true),
      throwsArgumentError,
    );
    // Already answered.
    repo.requestConsent(linked);
    repo.respondToAccessRequest(linked, approve: false);
    expect(
      () => repo.respondToAccessRequest(linked, approve: true),
      throwsArgumentError,
    );
    expect(consent(), DemoConsentState.rejected);
  });

  test('a rejected center can ask again', () {
    repo.requestConsent(linked);
    repo.respondToAccessRequest(linked, approve: false);
    repo.requestConsent(linked);
    expect(pending(), [linked]);
  });

  test('reset clears requests', () {
    repo.requestConsent(linked);
    repo.reset();
    expect(pending(), isEmpty);
    expect(consent(), DemoConsentState.notRequested);
  });

  test('the shared controller notifies every role on a response', () {
    final demo = DemoController(repo);
    addTearDown(demo.dispose);
    var notified = 0;
    demo.addListener(() => notified++);
    demo.requestConsent(linked);
    demo.respondToAccessRequest(linked, approve: true);
    expect(notified, 2);
    expect(demo.data.customerById(linked)!.consent, DemoConsentState.approved);
  });
}
