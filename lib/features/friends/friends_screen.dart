import 'package:material_ui/material_ui.dart';

import '../../core/l10n/friend_copy.dart';
import '../../core/widgets/mon_card.dart';
import '../../demo/demo_accounts.dart';
import '../auth/account.dart';
import '../profile/avatar.dart';
import 'friends.dart';
import 'invite_screen.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({
    super.key,
    required this.store,
    required this.me,
    this.invite,
  });
  final FriendStore store;
  final Peer me;
  final Peer? invite;
  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final query = TextEditingController();
  Relation tab = Relation.friends;
  late Stream<List<Peer>> feed;
  Peer? match;
  String? message;
  bool busy = false;
  int revision = 0;

  @override
  void initState() {
    super.initState();
    feed = widget.store.watch();
    if (widget.invite != null) {
      query.text = widget.invite!.link;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _find();
      });
    }
  }

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  void _tab(Relation value) {
    setState(() {
      revision++;
      match = null;
      message = null;
      query.clear();
      if (tab == Relation.blocked || value == Relation.blocked)
        feed = widget.store.watch(blocked: value == Relation.blocked);
      tab = value;
    });
  }

  Future<void> _find() async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    final request = ++revision;
    setState(() {
      busy = true;
      match = null;
      message = null;
      if (tab == Relation.blocked) {
        tab = Relation.friends;
        feed = widget.store.watch();
      }
    });
    try {
      final result = await resolveFriend(
        widget.store,
        query.text,
        widget.me.id,
      );
      if (mounted && request == revision) match = result;
    } catch (e) {
      if (mounted && request == revision) message = context.socialError(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _scan() async {
    final raw = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(builder: (_) => const ScanScreen()),
    );
    if (!mounted || raw == null) return;
    query.text = raw;
    await _find();
  }

  String _label(FriendAction a) => context.social(Social.values.byName(a.name));

  Future<void> _act(Peer peer, FriendAction action) async {
    if (busy) return;
    ReportReason? reason;
    if (action == FriendAction.report) {
      reason = await showDialog<ReportReason>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text('${_label(action)} @${peer.username}'),
          children: [
            for (final r in ReportReason.values)
              SimpleDialogOption(
                key: ValueKey('reason-${r.name}'),
                onPressed: () => Navigator.pop(ctx, r),
                child: Text(ctx.social(Social.values.byName(r.name))),
              ),
          ],
        ),
      );
      if (reason == null) return;
    } else if (action == FriendAction.block ||
        action == FriendAction.remove ||
        action == FriendAction.accept ||
        action == FriendAction.send ||
        action == FriendAction.unblock) {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('${_label(action)} · @${peer.username}?'),
          scrollable: true,
          content: action == FriendAction.block
              ? Text(ctx.social(Social.blockInfo))
              : action == FriendAction.send || action == FriendAction.accept
              ? Text(ctx.social(Social.privacy))
              : null,
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.social(Social.back)),
            ),
            FilledButton(
              key: const ValueKey('friend-confirm'),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(_label(action)),
            ),
          ],
        ),
      );
      if (accepted != true) return;
    }
    if (!mounted) return;
    setState(() {
      busy = true;
      message = null;
    });
    try {
      await widget.store.act(peer, action, reason: reason);
      if (!mounted) return;
      if (action != FriendAction.report) {
        _tab(switch (action) {
          FriendAction.send => Relation.sent,
          FriendAction.accept => Relation.friends,
          FriendAction.block || FriendAction.unblock => Relation.blocked,
          _ => tab,
        });
      }
      final result = switch (action) {
        FriendAction.accept => Social.accepted,
        FriendAction.report => Social.reported,
        FriendAction.send => Social.sent,
        _ => Social.done,
      };
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(context.social(result)),
            duration: const Duration(seconds: 2),
          ),
        );
    } catch (e) {
      if (mounted) message = context.socialError(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget _buttons(Peer peer) {
    final primary = switch (peer.state) {
      Relation.none => FriendAction.send,
      Relation.sent => FriendAction.cancel,
      Relation.received => FriendAction.accept,
      Relation.friends => FriendAction.remove,
      Relation.blocked => FriendAction.unblock,
    };
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (primary == FriendAction.send || primary == FriendAction.accept)
          FilledButton(
            key: ValueKey('friend-${primary.name}-${peer.id}'),
            onPressed: busy ? null : () => _act(peer, primary),
            child: Text(_label(primary)),
          )
        else
          OutlinedButton(
            key: ValueKey('friend-${primary.name}-${peer.id}'),
            onPressed: busy ? null : () => _act(peer, primary),
            child: Text(_label(primary)),
          ),
        if (peer.state == Relation.received)
          OutlinedButton(
            key: ValueKey('friend-decline-${peer.id}'),
            onPressed: busy ? null : () => _act(peer, FriendAction.decline),
            child: Text(_label(FriendAction.decline)),
          ),
        if (peer.state != Relation.blocked)
          PopupMenuButton<FriendAction>(
            key: ValueKey('friend-more-${peer.id}'),
            enabled: !busy,
            tooltip: context.social(Social.more),
            onSelected: (action) => _act(peer, action),
            itemBuilder: (_) => [
              for (final a in [FriendAction.block, FriendAction.report])
                PopupMenuItem(value: a, child: Text(_label(a))),
            ],
          ),
      ],
    );
  }

  Widget _peer(Peer peer) => MonCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        if (peer.state == Relation.friends)
          _FriendIdentity(
            key: ValueKey(peer.id),
            store: widget.store,
            peer: peer,
            buttons: _buttons,
          )
        else ...[
          Text(
            '@${peer.username}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          _buttons(peer),
        ],
      ],
    ),
  );

  Widget _list() => StreamBuilder<List<Peer>>(
    key: ValueKey(tab == Relation.blocked),
    stream: feed,
    builder: (context, snapshot) {
      if (snapshot.hasError)
        return Column(
          children: [
            Text(context.socialError(snapshot.error)),
            OutlinedButton(
              onPressed: () => setState(() {
                feed = widget.store.watch(blocked: tab == Relation.blocked);
              }),
              child: Text(context.social(Social.retry)),
            ),
          ],
        );
      if (!snapshot.hasData) return const LinearProgressIndicator();
      final all = snapshot.data!;
      final shown = all.where((p) => p.state == tab).toList();
      final result = match;
      if (result != null) {
        final current = all.where((p) => p.id == result.id).firstOrNull;
        return _peer(
          Peer(result.id, result.username, current?.state ?? result.state),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final entry in const {
                Relation.friends: Social.friends,
                Relation.received: Social.incoming,
                Relation.sent: Social.outgoing,
                Relation.blocked: Social.blocked,
              }.entries)
                ChoiceChip(
                  key: ValueKey('friends-${entry.key.name}'),
                  label: Text(
                    context.social(entry.value) +
                        (entry.key == Relation.received &&
                                tab != Relation.blocked
                            ? ' (${all.where((p) => p.state == Relation.received).length})'
                            : ''),
                  ),
                  selected: tab == entry.key,
                  onSelected: busy ? null : (_) => _tab(entry.key),
                ),
            ],
          ),
          if (shown.isEmpty)
            MonCard(
              child: Text(
                context.social(
                  tab == Relation.blocked
                      ? Social.noBlocks
                      : tab == Relation.friends
                      ? Social.empty
                      : Social.noRequests,
                ),
              ),
            ),
          for (final p in shown) _peer(p),
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.social(Social.friends)),
      actions: [
        IconButton(
          key: const ValueKey('my-qr'),
          tooltip: context.social(Social.qr),
          icon: const Icon(Icons.qr_code_rounded),
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => InviteScreen(me: widget.me),
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('scan-qr'),
          tooltip: context.social(Social.scan),
          icon: const Icon(Icons.qr_code_scanner),
          onPressed: busy ? null : _scan,
        ),
      ],
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                if (widget.store is DemoFriends)
                  Text(
                    Localizations.localeOf(context).languageCode == 'vi'
                        ? 'DEMO · Tìm @an_mon để thử gửi lời mời. Mọi thay đổi chỉ có trong phiên này.'
                        : 'DEMO · Find @an_mon to try sending a request. Changes last for this session only.',
                  ),
                TextField(
                  key: const ValueKey('friend-query'),
                  controller: query,
                  autocorrect: false,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    labelText: context.social(Social.query),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: context.social(Social.clear),
                      key: const ValueKey('clear-query'),
                      icon: const Icon(Icons.close),
                      onPressed: () => _tab(tab),
                    ),
                  ),
                  onChanged: (_) => setState(() {
                    revision++;
                    match = null;
                    message = null;
                  }),
                  onSubmitted: (_) => _find(),
                ),
                FilledButton.icon(
                  key: const ValueKey('friend-find'),
                  onPressed: busy ? null : _find,
                  icon: const Icon(Icons.search),
                  label: Text(context.social(Social.find)),
                ),
                if (busy) const LinearProgressIndicator(),
                if (message != null)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      message!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                _list(),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _FriendIdentity extends StatefulWidget {
  const _FriendIdentity({
    super.key,
    required this.store,
    required this.peer,
    required this.buttons,
  });
  final Widget Function(Peer) buttons;
  final FriendStore store;
  final Peer peer;
  @override
  State<_FriendIdentity> createState() => _FriendIdentityState();
}

class _FriendIdentityState extends State<_FriendIdentity> {
  late final stream = widget.store.profile(widget.peer.id);

  @override
  Widget build(BuildContext context) => StreamBuilder<Profile?>(
    stream: stream,
    builder: (context, snapshot) {
      final p = snapshot.data;
      if (snapshot.connectionState == ConnectionState.waiting)
        return const LinearProgressIndicator();
      if (p == null || snapshot.hasError) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.social(Social.hidden)),
            widget.buttons(widget.peer),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          TextButton(
            key: ValueKey('view-${widget.peer.id}'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurface,
            ),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) =>
                    _ProfileDetail(id: widget.peer.id, store: widget.store),
              ),
            ),
            child: Row(
              children: [
                ProfileAvatar(p.avatar, p.photo, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text('@${p.username}'),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
          widget.buttons(Peer(widget.peer.id, p.username, Relation.friends)),
        ],
      );
    },
  );
}

class _ProfileDetail extends StatefulWidget {
  const _ProfileDetail({required this.id, required this.store});
  final String id;
  final FriendStore store;
  @override
  State<_ProfileDetail> createState() => _ProfileDetailState();
}

class _ProfileDetailState extends State<_ProfileDetail> {
  late final stream = widget.store.profile(widget.id);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.social(Social.friends))),
    body: StreamBuilder<Profile?>(
      stream: stream,
      builder: (context, snapshot) {
        final p = snapshot.data;
        if (snapshot.connectionState == ConnectionState.waiting)
          return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError || p == null)
          return Center(child: Text(context.social(Social.hidden)));
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                ProfileAvatar(p.avatar, p.photo, size: 160),
                Text(p.name, style: Theme.of(context).textTheme.headlineMedium),
                Text(
                  '@${p.username}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
