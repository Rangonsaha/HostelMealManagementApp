import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hostel_meal/core/design/tokens.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/core/widgets/async_views.dart';
import 'package:hostel_meal/core/widgets/brand.dart';
import 'package:hostel_meal/core/widgets/primary_button.dart';
import 'package:hostel_meal/features/auth/presentation/auth_controller.dart';
import 'package:hostel_meal/features/hostels/data/hostels_repository.dart';
import 'package:hostel_meal/features/hostels/domain/hostel_models.dart';
import 'package:material_ui/material_ui.dart';


/// A user belongs to one hostel. If they have it, it opens directly;
/// otherwise they can join one with a code or create one.
class HostelListScreen extends ConsumerStatefulWidget {
  const HostelListScreen({super.key});

  @override
  ConsumerState<HostelListScreen> createState() => _HostelListScreenState();
}

class _HostelListScreenState extends ConsumerState<HostelListScreen> {
  bool _forwarded = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual<AsyncValue<List<HostelSummary>>>(myHostelsProvider, (_, next) {
      final list = next.asData?.value;
      if (!_forwarded && list != null && list.isNotEmpty && mounted) {
        _forwarded = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go('/h/${list.first.id}/home');
        });
      }
    }, fireImmediately: true);
  }

  @override
  Widget build(BuildContext context) {
    final hostels = ref.watch(myHostelsProvider);
    final auth = ref.watch(authControllerProvider);
    final name = auth is AuthSignedIn ? auth.user.name : '';

    return Scaffold(
      appBar: AppBar(
        title: const BrandMark(size: 28),
        actions: [
          TextButton(
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            style: TextButton.styleFrom(foregroundColor: context.palette.textSecondary),
            child: Text(context.l10n.logOut),
          ),
          const SizedBox(width: Space.x2),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myHostelsProvider.future),
        child: AsyncValueView<List<HostelSummary>>(
          value: hostels,
          onRetry: () => ref.invalidate(myHostelsProvider),
          // With a hostel, initState forwards to it.
          data: (list) => list.isEmpty ? _NoHostel(name: name) : const LoadingView(),
        ),
      ),
    );
  }
}

class _NoHostel extends StatelessWidget {
  const _NoHostel({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.x6, Space.x4, Space.x6, Space.x8),
      children: [
        ScreenIntro(
          title: name.isEmpty ? context.l10n.joinYourHostel : context.l10n.signedInAs(name),
          message: context.l10n.noHostelMessage,
        ),
        const SizedBox(height: Space.x8),
        PrimaryButton(label: context.l10n.joinWithCode, onPressed: () => context.push('/hostels/join')),
        const SizedBox(height: Space.x3),
        SecondaryButton(label: context.l10n.createAHostel, onPressed: () => context.push('/hostels/create')),
      ],
    );
  }
}
