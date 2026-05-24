# Known Testing Issues

## Issue 1 — `widget_test.dart` fails with `!timersPending`

**Status:** Unresolved  
**Introduced in:** Phase 4 / Phase 5  
**Affected file:** `test/widget_test.dart` (all 3 tests)

### Error

```
Failed assertion: line 2242 pos 12: '!timersPending'
```

Flutter's `AutomatedTestWidgetsFlutterBinding` fires this assertion after a
`testWidgets` function returns if any Dart `Timer` objects are still alive.

### Root cause

`AppShell` uses `IndexedStack`, which mounts all three screens at startup.
Before Phase 4/5 the POS and Invoices screens were stubs with no providers;
after Phase 4/5 they subscribe to Riverpod providers backed by live Drift streams:

| Provider | Kind | Stream origin |
|----------|------|---------------|
| `posProductsProvider` | `StreamProvider<List<Product>>` | `productRepositoryProvider.watchAll()` |
| `invoiceListNotifierProvider` | `AsyncNotifierProvider` | `invoiceRepositoryProvider.watchAll()` |

When these providers mount, they open Drift database streams. Something in that
chain (suspected: Riverpod's internal debounce or Drift's change-notification
machinery) schedules a `Timer` that is still pending when the test function exits,
triggering the assertion.

### What was already tried

| Attempt | Result |
|---------|--------|
| Replace `pumpAndSettle()` with `pump()` + `pump(Duration(milliseconds: 100))` | Still fails — 100 ms is not enough to drain all timers |
| Override `appDatabaseProvider` with in-memory SQLite (`NativeDatabase.memory()`) inside the test's `ProviderScope` | Still fails — timer issue persists even without a file-based DB |

### Suggested next approaches

1. **Override the stream providers directly** — provide fake implementations of
   `posProductsProvider` and `invoiceListNotifierProvider` that return static
   empty data with no open streams:
   ```dart
   posProductsProvider.overrideWith((ref) => Stream.value([])),
   invoiceListNotifierProvider.overrideWith(() => _FakeInvoiceListNotifier()),
   ```
2. **Pump for a longer duration** — try `pump(const Duration(seconds: 3))` to
   drain debounce timers that fire beyond the 100 ms window.
3. **Convert `posProductsProvider` to `AsyncNotifier` pattern** — the other
   stream-backed notifiers (`ProductListNotifier`, `CategoryListNotifier`) use
   a Completer-based `AsyncNotifier` and did not cause this issue in Phase 1-3.
   Converting `posProductsProvider` away from `StreamProvider` may avoid the
   extra timer activity.
4. **Investigate Drift debounce interval** — check Drift internals for any
   `Timer` scheduled during `watch()` subscription setup and determine whether
   pumping beyond that interval resolves the issue.

### Key file locations

| File | Relevance |
|------|-----------|
| `lib/core/routing/app_shell.dart` | `IndexedStack` mounts all screens at startup |
| `lib/features/pos/viewmodels/pos_notifier.dart:60` | `posProductsProvider = StreamProvider` |
| `lib/features/invoices/viewmodels/invoice_list_notifier.dart:15` | `InvoiceListNotifier extends AsyncNotifier` |
| `test/widget_test.dart` | Failing tests |

---

## Issue 2 — `product_list_notifier_test.dart` lines 114 and 131

**Status:** Pre-existing (not introduced by Phase 4/5)  
**Affected file:** `test/features/inventory/viewmodels/product_list_notifier_test.dart`

Static analysis reports a missing required `id` parameter when constructing a
`Product` object directly in the test. These lines predate Phase 4/5 and are
**not** part of the current work scope.
